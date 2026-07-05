import gleam/option
import gleeunit
import gleeunit/should
import reef_canonical/config
import reef_canonical/index.{IndexEntry}
import reef_canonical/lockfile
import reef_canonical/registry

pub fn main() {
  gleeunit.main()
}

// --- config ---

pub fn tarball_url_test() {
  let cfg =
    config.Config(registry: "https://packages.fhir.org", cache_dir: "/tmp")
  config.tarball_url(cfg, "hl7.fhir.uv.tools", "0.4.0")
  |> should.equal("https://packages.fhir.org/hl7.fhir.uv.tools/0.4.0")
}

pub fn tarball_url_trailing_slash_test() {
  let cfg = config.Config(registry: "https://example.org/", cache_dir: "/tmp")
  config.tarball_url(cfg, "pkg", "1.0.0")
  |> should.equal("https://example.org/pkg/1.0.0")
}

pub fn package_dirs_test() {
  let cfg = config.Config(registry: "r", cache_dir: "/cache")
  config.package_dir(cfg, "pkg", "1.0.0")
  |> should.equal("/cache/pkg-1.0.0")
  config.package_content_dir(cfg, "pkg", "1.0.0")
  |> should.equal("/cache/pkg-1.0.0/package")
}

// --- index round-trip ---

pub fn index_json_round_trip_test() {
  let entries = [
    IndexEntry(
      url: "http://hl7.org/fhir/StructureDefinition/Patient",
      resource_type: "StructureDefinition",
      id: option.Some("Patient"),
      version: option.Some("4.0.1"),
      file: "StructureDefinition-Patient.json",
    ),
    IndexEntry(
      url: "http://hl7.org/fhir/ValueSet/example",
      resource_type: "ValueSet",
      id: option.None,
      version: option.None,
      file: "ValueSet-example.json",
    ),
  ]

  let text = index.to_json(entries)
  index.from_json(text)
  |> should.be_ok
  |> should.equal(entries)
}

pub fn index_find_test() {
  let entries = [
    IndexEntry(
      "http://a/X",
      "StructureDefinition",
      option.None,
      option.None,
      "X.json",
    ),
    IndexEntry("http://a/Y", "ValueSet", option.None, option.None, "Y.json"),
  ]

  index.find(entries, "http://a/Y")
  |> should.be_some
  |> fn(e) { e.file }
  |> should.equal("Y.json")

  index.find(entries, "http://a/missing")
  |> should.be_none
}

pub fn index_find_ignores_version_suffix_test() {
  let entries = [
    IndexEntry(
      "http://a/X",
      "StructureDefinition",
      option.None,
      option.Some("1.0.0"),
      "X.json",
    ),
  ]
  // A `url|version` query resolves by base URL.
  index.find(entries, "http://a/X|1.0.0")
  |> should.be_some
}

pub fn resolve_explicit_version_is_passthrough_test() {
  // An explicit version needs no network round-trip.
  let cfg = config.default()
  registry.resolve_version(cfg, "hl7.fhir.r4.core", "4.0.1")
  |> should.equal(Ok("4.0.1"))
}

pub fn split_version_test() {
  index.split_version("http://a/X|2.0.0")
  |> should.equal(#("http://a/X", option.Some("2.0.0")))

  index.split_version("http://a/X")
  |> should.equal(#("http://a/X", option.None))
}

pub fn lockfile_roundtrip_test() {
  let entries = [
    lockfile.LockEntry("hl7.fhir.r4.core", "4.0.1"),
    lockfile.LockEntry("hl7.terminology.r4", "5.0.0"),
  ]
  let text = lockfile.to_json(entries)
  lockfile.from_json(text) |> should.be_ok |> should.equal(entries)
  lockfile.to_specs(entries)
  |> should.equal([
    #("hl7.fhir.r4.core", "4.0.1"),
    #("hl7.terminology.r4", "5.0.0"),
  ])
}
