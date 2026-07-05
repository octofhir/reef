//// reef — FHIR toolkit CLI.
////
//// Commands backed by the working core libraries:
////   parse / fhirpath          FHIRPath inspection + evaluation (reef_fhirpath)
////   canonical / download      FHIR package install + resolve (reef_canonical)
////   validate                  Resource validation against a SD (reef_schema)
//// Remaining toolkit commands (fsh, cql, sof) are on the roadmap in PLAN.md
//// and print a not-yet-implemented notice.

import argv
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import reef_canonical
import reef_canonical/config.{type Config}
import reef_canonical/resolver
import reef_cli/conformance
import reef_fhirpath
import reef_fhirpath/json
import reef_fhirpath/value.{type FhirValue}
import reef_schema
import reef_schema/schema
import reef_schema/validate
import simplifile

pub fn main() {
  case argv.load().arguments {
    ["parse", "--tokens", expr] -> cmd_tokens(expr)
    ["parse", "--ast", expr] -> cmd_ast(expr)
    ["parse", expr] -> cmd_ast(expr)

    ["fhirpath", expr, "--data", data] -> eval(expr, data)
    ["fhirpath", expr, file] -> eval_file(expr, file)

    // FHIR package management (reef_canonical)
    ["canonical", "install", name, version, "--deps", "--lock"] ->
      cmd_install_tree(name, version, True)
    ["canonical", "install", name, "--deps", "--lock"] ->
      cmd_install_tree(name, "latest", True)
    ["canonical", "install", name, version, "--deps"] ->
      cmd_install_tree(name, version, False)
    ["canonical", "install", name, "--deps"] ->
      cmd_install_tree(name, "latest", False)
    ["canonical", "restore"] -> cmd_restore("reef.lock")
    ["canonical", "restore", path] -> cmd_restore(path)
    ["canonical", "install", name, version] -> cmd_install(name, version)
    ["canonical", "install", name] -> cmd_install(name, "latest")
    ["download", name, version] -> cmd_install(name, version)
    ["download", name] -> cmd_install(name, "latest")
    ["canonical", "remove", name, version] -> cmd_remove(name, version)
    ["canonical", "list"] -> cmd_list()
    ["canonical", "resolve", url] -> cmd_resolve(url)
    ["resolve", url] -> cmd_resolve(url)

    // FHIRPath conformance runner (dev tool)
    ["conformance"] -> conformance.run("../../test-cases")
    ["conformance", dir] -> conformance.run(dir)

    ["validate", file, "--profile", url] -> cmd_validate(file, Ok(url))
    ["validate", file] -> cmd_validate(file, Error(Nil))

    ["fsh", ..] | ["cql", ..] | ["sof", ..] -> not_yet(argv.load().arguments)

    [] | ["help"] | ["--help"] | ["-h"] -> print_help()
    other -> {
      io.println("reef: unknown command: " <> string.join(other, " "))
      io.println("")
      print_help()
    }
  }
}

fn cmd_ast(expr: String) {
  case reef_fhirpath.parse(expr) {
    Ok(ast) -> io.println(string.inspect(ast))
    Error(e) -> fail("parse error: " <> string.inspect(e))
  }
}

fn cmd_tokens(expr: String) {
  case reef_fhirpath.tokenize(expr) {
    Ok(tokens) -> io.println(string.inspect(tokens))
    Error(e) -> fail("tokenize error: " <> string.inspect(e))
  }
}

fn eval_file(expr: String, file: String) {
  case simplifile.read(file) {
    Ok(contents) -> eval(expr, contents)
    Error(e) -> fail("cannot read " <> file <> ": " <> string.inspect(e))
  }
}

fn eval(expr: String, data: String) {
  case json.parse(data) {
    Error(e) -> fail(e)
    Ok(resource) ->
      case reef_fhirpath.evaluate(expr, resource) {
        Ok(collection) ->
          collection
          |> list.map(format_value)
          |> string.join("\n")
          |> io.println
        Error(e) -> fail("evaluation error: " <> string.inspect(e))
      }
  }
}

fn format_value(v: FhirValue) -> String {
  case v {
    value.Boolean(b) ->
      case b {
        True -> "true"
        False -> "false"
      }
    value.String(s) -> s
    value.Integer(i) -> string.inspect(i)
    value.Decimal(f) -> string.inspect(f)
    value.Date(s) | value.DateTime(s) | value.Time(s) -> s
    value.Quantity(n, unit) -> string.inspect(n) <> " '" <> unit <> "'"
    other -> string.inspect(other)
  }
}

// --- validation ---

fn cmd_validate(file: String, profile: Result(String, Nil)) {
  case simplifile.read(file) {
    Error(e) -> fail("cannot read " <> file <> ": " <> string.inspect(e))
    Ok(resource_json) ->
      case resource_type_of(resource_json) {
        Error(_) -> fail("resource has no resourceType")
        Ok(rt) -> validate_with_sd(rt, profile, resource_json)
      }
  }
}

fn validate_with_sd(
  resource_type: String,
  profile: Result(String, Nil),
  resource_json: String,
) {
  let cfg = reef_canonical.default_config()
  // Validate against the named profile if given, else the core type SD.
  let #(schema_result, missing_hint) = case profile {
    Ok(url) -> #(sd_for_url(cfg, url), "profile " <> url <> " is not installed")
    Error(_) -> #(
      sd_for_type(cfg, resource_type),
      "no StructureDefinition for "
        <> resource_type
        <> " — install the core package (e.g. `reef canonical install hl7.fhir.r4.core 4.0.1`)",
    )
  }
  case schema_result {
    Error(_) -> fail(missing_hint)
    Ok(sch) ->
      // Recurse into named complex types by resolving their SDs on demand.
      case
        reef_schema.validate_json_with(sch, resource_json, sd_resolver(cfg))
      {
        Error(_) -> fail("could not validate")
        Ok(issues) -> print_issues(issues)
      }
  }
}

/// Resolve a type name to its parsed FHIRSchema via the installed core SD.
fn sd_for_type(cfg: Config, type_name: String) -> Result(schema.Schema, Nil) {
  sd_for_url(cfg, "http://hl7.org/fhir/StructureDefinition/" <> type_name)
}

/// Resolve a canonical URL to its parsed FHIRSchema.
fn sd_for_url(cfg: Config, url: String) -> Result(schema.Schema, Nil) {
  case reef_canonical.resolve(cfg, url) {
    Ok(resolved) ->
      case schema.parse(resolved.content) {
        Ok(sch) -> Ok(sch)
        Error(_) -> Error(Nil)
      }
    Error(_) -> Error(Nil)
  }
}

fn sd_resolver(cfg: Config) -> validate.Resolver {
  fn(type_name) { sd_for_type(cfg, type_name) }
}

fn print_issues(issues: List(validate.Issue)) {
  case issues {
    [] -> io.println("valid ✓")
    _ ->
      list.each(issues, fn(i) {
        let sev = case i.severity {
          validate.Violation -> "error  "
          validate.Warning -> "warning"
        }
        io.println(
          sev <> " [" <> i.code <> "]  " <> i.path <> ": " <> i.message,
        )
      })
  }
}

fn resource_type_of(resource_json: String) -> Result(String, Nil) {
  case json.parse(resource_json) {
    Ok(value.Object(props)) ->
      case dict.get(props, "resourceType") {
        Ok(value.String(rt)) -> Ok(rt)
        _ -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

// --- FHIR package commands ---

fn cmd_install(name: String, version_spec: String) {
  let cfg = reef_canonical.default_config()
  io.println("Installing " <> name <> "@" <> version_spec <> " …")
  case reef_canonical.install_spec(cfg, name, version_spec) {
    Ok(report) ->
      io.println("Installed " <> reef_canonical.report_to_string(report))
    Error(e) -> fail(reef_canonical.install_error_to_string(e))
  }
}

fn cmd_install_tree(name: String, version_spec: String, write_lock: Bool) {
  let cfg = reef_canonical.default_config()
  io.println("Installing " <> name <> "@" <> version_spec <> " with deps …")
  let report = reef_canonical.install_tree(cfg, name, version_spec)
  print_tree_report(report)
  case write_lock {
    True ->
      case reef_canonical.write_lock("reef.lock", report) {
        Ok(_) -> io.println("Wrote reef.lock")
        Error(e) -> fail(e)
      }
    False -> Nil
  }
}

fn cmd_restore(path: String) {
  let cfg = reef_canonical.default_config()
  io.println("Restoring from " <> path <> " …")
  case reef_canonical.restore(cfg, path) {
    Ok(report) -> print_tree_report(report)
    Error(e) -> fail(e)
  }
}

fn print_tree_report(report: reef_canonical.TreeReport) {
  list.each(report.installed, fn(i) {
    io.println(
      "  installed "
      <> i.name
      <> "@"
      <> i.version
      <> " ("
      <> int.to_string(i.resource_count)
      <> " resources)",
    )
  })
  case report.failed {
    [] -> io.println("Done.")
    failures -> {
      io.println("Failed:")
      list.each(failures, fn(f) { io.println("  " <> f) })
    }
  }
}

fn cmd_remove(name: String, version: String) {
  let cfg = reef_canonical.default_config()
  case reef_canonical.remove(cfg, name, version) {
    Ok(_) -> io.println("Removed " <> name <> "@" <> version)
    Error(e) -> fail(e)
  }
}

fn cmd_list() {
  let cfg = reef_canonical.default_config()
  case reef_canonical.list_installed(cfg) {
    Ok([]) -> io.println("No packages installed.")
    Ok(packages) -> {
      io.println("Installed packages:")
      list.each(packages, fn(p) { io.println("  " <> p) })
    }
    Error(e) -> fail(resolver.error_to_string(e))
  }
}

fn cmd_resolve(url: String) {
  let cfg = reef_canonical.default_config()
  case reef_canonical.resolve(cfg, url) {
    Ok(resolved) -> io.println(resolved.content)
    Error(e) -> fail(resolver.error_to_string(e))
  }
}

fn not_yet(args: List(String)) {
  io.println(
    "reef " <> string.join(args, " ") <> ": not implemented yet — see PLAN.md",
  )
}

fn fail(message: String) {
  io.println_error("error: " <> message)
}

fn print_help() {
  io.println(
    "reef — a FHIR toolkit, built in Gleam

USAGE:
  reef <command> [args]

COMMANDS:
  parse <expr>              Show the AST of a FHIRPath expression
  parse --tokens <expr>     Show the token stream of a FHIRPath expression
  fhirpath <expr> <file>    Evaluate a FHIRPath expression over a FHIR JSON file
  fhirpath <expr> --data J  Evaluate over an inline JSON string

  canonical install <n> [v] Install a FHIR package (v: exact, latest, or a
                            semver range like ^0.4.0; defaults to latest)
  canonical install <n> [v] --deps [--lock]
                            Also install transitive deps (--lock writes reef.lock)
  canonical restore [path]  Reinstall exact versions from a lockfile (reef.lock)
  download <name> [version] Alias for `canonical install`
  canonical remove <n> <v>  Remove an installed package version
  canonical list            List installed FHIR packages
  canonical resolve <url>   Resolve a canonical URL to its resource
  resolve <url>             Alias for `canonical resolve`

  validate <resource.json>  Validate a resource against its StructureDefinition
                            (resolves the core SD from installed packages)
  validate <res.json> --profile <url>
                            Validate against a specific profile canonical URL
  help                      Show this help

ROADMAP (not implemented yet — see PLAN.md):
  fsh, cql, sof",
  )
}
