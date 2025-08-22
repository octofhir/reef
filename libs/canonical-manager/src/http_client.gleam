/// HTTP client implementation for registry communication
/// 
/// This module provides HTTP operations for communicating with FHIR package
/// registries, including authentication, retries, and error handling.

import gleam/dict.{type Dict}
import gleam/result
import gleam/option.{type Option}
import gleam/string
import gleam/int
import gleam/list
import gleam/bit_array
import error.{
  type CanonicalManagerError,
  network_error,
  authentication_error,
  registry_error,
}

/// HTTP method types
pub type HttpMethod {
  Get
  Post
  Put
  Delete
  Head
}

/// HTTP request configuration
pub type HttpRequest {
  HttpRequest(
    method: HttpMethod,
    url: String,
    headers: Dict(String, String),
    body: Option(BitArray),
    timeout_ms: Int,
  )
}

/// HTTP response data
pub type HttpResponse {
  HttpResponse(
    status_code: Int,
    headers: Dict(String, String),
    body: BitArray,
  )
}

/// HTTP client configuration
pub type HttpClientConfig {
  HttpClientConfig(
    user_agent: String,
    default_timeout_ms: Int,
    max_retries: Int,
    retry_delay_ms: Int,
    follow_redirects: Bool,
  )
}

/// HTTP client with configuration
pub type HttpClient {
  HttpClient(
    config: HttpClientConfig,
    default_headers: Dict(String, String),
  )
}

/// Create a new HTTP client with default configuration
pub fn new_client() -> HttpClient {
  let config = HttpClientConfig(
    user_agent: "fhir-canonical-manager-gleam/0.1.0",
    default_timeout_ms: 30000,
    max_retries: 3,
    retry_delay_ms: 1000,
    follow_redirects: True,
  )
  
  let default_headers = dict.new()
    |> dict.insert("User-Agent", config.user_agent)
    |> dict.insert("Accept", "application/json")
    |> dict.insert("Content-Type", "application/json")
  
  HttpClient(
    config: config,
    default_headers: default_headers,
  )
}

/// Create an HTTP client with custom configuration
pub fn new_client_with_config(config: HttpClientConfig) -> HttpClient {
  let default_headers = dict.new()
    |> dict.insert("User-Agent", config.user_agent)
    |> dict.insert("Accept", "application/json")
    |> dict.insert("Content-Type", "application/json")
  
  HttpClient(
    config: config,
    default_headers: default_headers,
  )
}

/// Add authentication header to the client
pub fn with_auth_token(client: HttpClient, token: String, token_type: String) -> HttpClient {
  let auth_header = token_type <> " " <> token
  let updated_headers = dict.insert(client.default_headers, "Authorization", auth_header)
  
  HttpClient(
    ..client,
    default_headers: updated_headers,
  )
}

/// Add custom header to the client
pub fn with_header(client: HttpClient, key: String, value: String) -> HttpClient {
  let updated_headers = dict.insert(client.default_headers, key, value)
  HttpClient(..client, default_headers: updated_headers)
}

/// Perform a GET request
pub fn get(client: HttpClient, url: String) -> Result(HttpResponse, CanonicalManagerError) {
  let request = HttpRequest(
    method: Get,
    url: url,
    headers: client.default_headers,
    body: option.None,
    timeout_ms: client.config.default_timeout_ms,
  )
  
  execute_request(client, request)
}

/// Perform a GET request with custom headers
pub fn get_with_headers(client: HttpClient, url: String, headers: Dict(String, String)) -> Result(HttpResponse, CanonicalManagerError) {
  let merged_headers = dict.merge(client.default_headers, headers)
  let request = HttpRequest(
    method: Get,
    url: url,
    headers: merged_headers,
    body: option.None,
    timeout_ms: client.config.default_timeout_ms,
  )
  
  execute_request(client, request)
}

/// Perform a POST request with JSON body
pub fn post_json(client: HttpClient, url: String, body: String) -> Result(HttpResponse, CanonicalManagerError) {
  let request = HttpRequest(
    method: Post,
    url: url,
    headers: client.default_headers,
    body: option.Some(bit_array.from_string(body)),
    timeout_ms: client.config.default_timeout_ms,
  )
  
  execute_request(client, request)
}

/// Perform a POST request with binary body
pub fn post_binary(client: HttpClient, url: String, body: BitArray, content_type: String) -> Result(HttpResponse, CanonicalManagerError) {
  let headers = dict.insert(client.default_headers, "Content-Type", content_type)
  let request = HttpRequest(
    method: Post,
    url: url,
    headers: headers,
    body: option.Some(body),
    timeout_ms: client.config.default_timeout_ms,
  )
  
  execute_request(client, request)
}

/// Check if a response indicates success (2xx status code)
pub fn is_success(response: HttpResponse) -> Bool {
  response.status_code >= 200 && response.status_code < 300
}

/// Check if a response indicates a client error (4xx status code)
pub fn is_client_error(response: HttpResponse) -> Bool {
  response.status_code >= 400 && response.status_code < 500
}

/// Check if a response indicates a server error (5xx status code)
pub fn is_server_error(response: HttpResponse) -> Bool {
  response.status_code >= 500 && response.status_code < 600
}

/// Check if a status code is retryable
pub fn is_retryable_status(status_code: Int) -> Bool {
  case status_code {
    429 -> True  // Too Many Requests
    502 -> True  // Bad Gateway
    503 -> True  // Service Unavailable
    504 -> True  // Gateway Timeout
    _ -> status_code >= 500 && status_code < 600
  }
}

/// Get response body as string
pub fn response_body_string(response: HttpResponse) -> Result(String, CanonicalManagerError) {
  case bit_array.to_string(response.body) {
    Ok(str) -> Ok(str)
    Error(_) -> Error(network_error("Failed to convert response body to string"))
  }
}

/// Get header value from response
pub fn get_header(response: HttpResponse, header_name: String) -> Option(String) {
  dict.get(response.headers, header_name)
  |> result.to_option
}

/// Execute HTTP request with retry logic
fn execute_request(client: HttpClient, request: HttpRequest) -> Result(HttpResponse, CanonicalManagerError) {
  execute_request_with_retries(client, request, client.config.max_retries)
}

fn execute_request_with_retries(client: HttpClient, request: HttpRequest, retries_left: Int) -> Result(HttpResponse, CanonicalManagerError) {
  case execute_single_request(request) {
    Ok(response) -> {
      case is_success(response) {
        True -> Ok(response)
        False -> {
          case is_retryable_status(response.status_code) && retries_left > 0 {
            True -> {
              // Wait before retry
              sleep_ms(client.config.retry_delay_ms)
              execute_request_with_retries(client, request, retries_left - 1)
            }
            False -> {
              // Convert HTTP error to appropriate error type
              convert_http_error(response)
            }
          }
        }
      }
    }
    Error(err) -> {
      case retries_left > 0 {
        True -> {
          sleep_ms(client.config.retry_delay_ms)
          execute_request_with_retries(client, request, retries_left - 1)
        }
        False -> Error(err)
      }
    }
  }
}

/// Execute a single HTTP request (platform-specific implementation)
fn execute_single_request(request: HttpRequest) -> Result(HttpResponse, CanonicalManagerError) {
  // This is a placeholder implementation
  // In a real implementation, this would use:
  // - gleam_http for HTTP operations
  // - Platform-specific HTTP client (hackney for Erlang, fetch for JavaScript)
  
  case validate_request(request) {
    Ok(_) -> {
      // Simulate HTTP request
      let response = HttpResponse(
        status_code: 200,
        headers: dict.new()
          |> dict.insert("content-type", "application/json")
          |> dict.insert("content-length", "42"),
        body: bit_array.from_string("{\"status\": \"ok\"}"),
      )
      Ok(response)
    }
    Error(err) -> Error(err)
  }
}

fn validate_request(request: HttpRequest) -> Result(Nil, CanonicalManagerError) {
  // Validate URL
  case string.is_empty(request.url) {
    True -> Error(network_error("URL cannot be empty"))
    False -> {
      case string.starts_with(request.url, "http://") || string.starts_with(request.url, "https://") {
        True -> Ok(Nil)
        False -> Error(network_error("URL must start with http:// or https://"))
      }
    }
  }
}

fn convert_http_error(response: HttpResponse) -> Result(HttpResponse, CanonicalManagerError) {
  case response.status_code {
    401 -> Error(authentication_error("Authentication required"))
    403 -> Error(authentication_error("Access forbidden"))
    404 -> Error(registry_error("Resource not found"))
    429 -> Error(network_error("Rate limit exceeded"))
    _ -> {
      case is_client_error(response) {
        True -> {
          case response_body_string(response) {
            Ok(body) -> Error(registry_error("Client error: " <> body))
            Error(_) -> Error(registry_error("Client error: " <> int.to_string(response.status_code)))
          }
        }
        False -> {
          case response_body_string(response) {
            Ok(body) -> Error(network_error("Server error: " <> body))
            Error(_) -> Error(network_error("Server error: " <> int.to_string(response.status_code)))
          }
        }
      }
    }
  }
}

/// Platform-specific sleep function (placeholder)
fn sleep_ms(milliseconds: Int) -> Nil {
  // In a real implementation, this would use:
  // - timer:sleep/1 for Erlang
  // - setTimeout for JavaScript
  // For now, this is a no-op
  Nil
}

/// Utility functions for building requests

pub fn build_url(base_url: String, path: String, query_params: List(#(String, String))) -> String {
  let clean_base = case string.ends_with(base_url, "/") {
    True -> string.drop_right(base_url, 1)
    False -> base_url
  }
  
  let clean_path = case string.starts_with(path, "/") {
    True -> path
    False -> "/" <> path
  }
  
  let base_with_path = clean_base <> clean_path
  
  case query_params {
    [] -> base_with_path
    _ -> base_with_path <> "?" <> encode_query_params(query_params)
  }
}

fn encode_query_params(params: List(#(String, String))) -> String {
  params
  |> list.map(fn(param) {
    let #(key, value) = param
    url_encode(key) <> "=" <> url_encode(value)
  })
  |> string.join("&")
}

fn url_encode(text: String) -> String {
  // Simple URL encoding (in practice would use proper URL encoding)
  text
  |> string.replace(" ", "%20")
  |> string.replace("&", "%26")
  |> string.replace("=", "%3D")
}