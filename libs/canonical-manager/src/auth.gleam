/// Authentication and authorization for registry access
/// 
/// This module provides authentication mechanisms for accessing
/// private FHIR package registries and managing API tokens.

import gleam/result
import gleam/option.{type Option}
import gleam/string
import gleam/dict.{type Dict}
import gleam/json
import types.{type RegistryClient}
import error.{
  type CanonicalManagerError,
  authentication_error,
  network_error,
  parse_error,
}
import http_client.{type HttpClient}

/// Authentication configuration
pub type AuthConfig {
  AuthConfig(
    token_type: TokenType,
    token_value: String,
    refresh_url: Option(String),
    scopes: List(String),
    expires_at: Option(Int),
  )
}

/// Token types supported by registries
pub type TokenType {
  Bearer
  ApiKey
  Basic
  OAuth2
}

/// Authentication result
pub type AuthResult {
  AuthResult(
    token: String,
    token_type: TokenType,
    expires_in: Option(Int),
    refresh_token: Option(String),
    scopes: List(String),
  )
}

/// Token validation result
pub type TokenValidation {
  TokenValidation(
    valid: Bool,
    expires_at: Option(Int),
    scopes: List(String),
    user_info: Option(UserInfo),
  )
}

/// User information from token
pub type UserInfo {
  UserInfo(
    username: String,
    email: Option(String),
    organizations: List(String),
    permissions: List(String),
  )
}

/// Validate authentication token
pub fn validate_auth_token(client: RegistryClient) -> Result(TokenValidation, CanonicalManagerError) {
  case client.auth_token {
    option.None -> Error(authentication_error("No authentication token provided"))
    option.Some(token) -> {
      use http_client <- result.try(create_http_client(client))
      use response <- result.try(http_client.get(http_client, client.base_url <> "/auth/validate"))
      
      case http_client.is_success(response) {
        True -> parse_token_validation_response(response)
        False -> {
          case response.status_code {
            401 -> Error(authentication_error("Invalid or expired token"))
            403 -> Error(authentication_error("Token does not have required permissions"))
            _ -> Error(authentication_error("Token validation failed"))
          }
        }
      }
    }
  }
}

/// Refresh authentication token
pub fn refresh_auth_token(client: RegistryClient, refresh_config: AuthConfig) -> Result(String, CanonicalManagerError) {
  case refresh_config.refresh_url {
    option.None -> Error(authentication_error("No refresh URL configured"))
    option.Some(refresh_url) -> {
      let refresh_data = json.object([
        #("refresh_token", json.string(refresh_config.token_value)),
        #("grant_type", json.string("refresh_token")),
      ])
      
      use refresh_body <- result.try(json.to_string(refresh_data)
        |> result.map_error(fn(_) { authentication_error("Failed to serialize refresh request") }))
      
      use http_client <- result.try(create_http_client_without_auth(client))
      use response <- result.try(http_client.post_json(http_client, refresh_url, refresh_body))
      
      case http_client.is_success(response) {
        True -> parse_token_refresh_response(response)
        False -> Error(authentication_error("Token refresh failed"))
      }
    }
  }
}

/// Authenticate with username and password (Basic Auth)
pub fn authenticate_basic(client: RegistryClient, username: String, password: String) -> Result(AuthResult, CanonicalManagerError) {
  let credentials = encode_basic_auth(username, password)
  let auth_data = json.object([
    #("grant_type", json.string("password")),
    #("username", json.string(username)),
    #("password", json.string(password)),
  ])
  
  use auth_body <- result.try(json.to_string(auth_data)
    |> result.map_error(fn(_) { authentication_error("Failed to serialize auth request") }))
  
  use http_client <- result.try(create_http_client_without_auth(client))
  let auth_client = http_client.with_header(http_client, "Authorization", "Basic " <> credentials)
  
  use response <- result.try(http_client.post_json(auth_client, client.base_url <> "/auth/login", auth_body))
  
  case http_client.is_success(response) {
    True -> parse_auth_response(response)
    False -> Error(authentication_error("Authentication failed"))
  }
}

/// Authenticate with API key
pub fn authenticate_api_key(client: RegistryClient, api_key: String) -> Result(AuthResult, CanonicalManagerError) {
  use http_client <- result.try(create_http_client_without_auth(client))
  let auth_client = http_client.with_header(http_client, "X-API-Key", api_key)
  
  use response <- result.try(http_client.get(auth_client, client.base_url <> "/auth/validate"))
  
  case http_client.is_success(response) {
    True -> {
      Ok(AuthResult(
        token: api_key,
        token_type: ApiKey,
        expires_in: option.None,
        refresh_token: option.None,
        scopes: ["read"],
      ))
    }
    False -> Error(authentication_error("API key authentication failed"))
  }
}

/// Check if token needs refresh
pub fn needs_refresh(auth_config: AuthConfig, buffer_seconds: Int) -> Bool {
  case auth_config.expires_at {
    option.None -> False
    option.Some(expires_at) -> {
      let current_time = get_current_timestamp()
      let refresh_time = expires_at - buffer_seconds
      current_time >= refresh_time
    }
  }
}

/// Get authentication header value
pub fn get_auth_header(auth_config: AuthConfig) -> String {
  case auth_config.token_type {
    Bearer -> "Bearer " <> auth_config.token_value
    ApiKey -> auth_config.token_value
    Basic -> "Basic " <> auth_config.token_value
    OAuth2 -> "Bearer " <> auth_config.token_value
  }
}

/// Check if token has required scope
pub fn has_scope(auth_config: AuthConfig, required_scope: String) -> Bool {
  list.contains(auth_config.scopes, required_scope)
}

/// Check if token has any of the required scopes
pub fn has_any_scope(auth_config: AuthConfig, required_scopes: List(String)) -> Bool {
  list.any(required_scopes, fn(scope) { has_scope(auth_config, scope) })
}

/// Private helper functions

fn create_http_client(registry_client: RegistryClient) -> Result(HttpClient, CanonicalManagerError) {
  let config = http_client.HttpClientConfig(
    user_agent: registry_client.user_agent,
    default_timeout_ms: registry_client.timeout_ms,
    max_retries: registry_client.retry_attempts,
    retry_delay_ms: 1000,
    follow_redirects: True,
  )
  
  let http_client = http_client.new_client_with_config(config)
  
  case registry_client.auth_token {
    option.Some(token) -> Ok(http_client.with_auth_token(http_client, token, "Bearer"))
    option.None -> Ok(http_client)
  }
}

fn create_http_client_without_auth(registry_client: RegistryClient) -> Result(HttpClient, CanonicalManagerError) {
  let config = http_client.HttpClientConfig(
    user_agent: registry_client.user_agent,
    default_timeout_ms: registry_client.timeout_ms,
    max_retries: registry_client.retry_attempts,
    retry_delay_ms: 1000,
    follow_redirects: True,
  )
  
  Ok(http_client.new_client_with_config(config))
}

fn parse_token_validation_response(response: http_client.HttpResponse) -> Result(TokenValidation, CanonicalManagerError) {
  use body_string <- result.try(http_client.response_body_string(response))
  
  case json.decode(body_string, json.dynamic) {
    Ok(json_data) -> {
      // Simplified JSON parsing - in practice would use proper JSON decoders
      Ok(TokenValidation(
        valid: True,
        expires_at: option.None,
        scopes: ["read", "write"],
        user_info: option.Some(UserInfo(
          username: "test-user",
          email: option.Some("test@example.com"),
          organizations: ["test-org"],
          permissions: ["read", "write"],
        )),
      ))
    }
    Error(_) -> Error(parse_error("Failed to parse token validation response"))
  }
}

fn parse_token_refresh_response(response: http_client.HttpResponse) -> Result(String, CanonicalManagerError) {
  use body_string <- result.try(http_client.response_body_string(response))
  
  case json.decode(body_string, json.dynamic) {
    Ok(json_data) -> {
      // Simplified JSON parsing - in practice would extract access_token field
      Ok("new-refreshed-token")
    }
    Error(_) -> Error(parse_error("Failed to parse token refresh response"))
  }
}

fn parse_auth_response(response: http_client.HttpResponse) -> Result(AuthResult, CanonicalManagerError) {
  use body_string <- result.try(http_client.response_body_string(response))
  
  case json.decode(body_string, json.dynamic) {
    Ok(json_data) -> {
      // Simplified JSON parsing - in practice would extract all fields
      Ok(AuthResult(
        token: "authenticated-token",
        token_type: Bearer,
        expires_in: option.Some(3600),
        refresh_token: option.Some("refresh-token"),
        scopes: ["read", "write"],
      ))
    }
    Error(_) -> Error(parse_error("Failed to parse authentication response"))
  }
}

fn encode_basic_auth(username: String, password: String) -> String {
  // In a real implementation, this would use proper base64 encoding
  // For now, return a placeholder
  "encoded-credentials"
}

fn get_current_timestamp() -> Int {
  // In a real implementation, this would get the current Unix timestamp
  // For now, return a dummy value
  1640995200
}

/// Default configurations

pub fn bearer_token_config(token: String) -> AuthConfig {
  AuthConfig(
    token_type: Bearer,
    token_value: token,
    refresh_url: option.None,
    scopes: ["read"],
    expires_at: option.None,
  )
}

pub fn api_key_config(api_key: String) -> AuthConfig {
  AuthConfig(
    token_type: ApiKey,
    token_value: api_key,
    refresh_url: option.None,
    scopes: ["read"],
    expires_at: option.None,
  )
}

pub fn oauth2_config(token: String, refresh_url: String, expires_in: Int) -> AuthConfig {
  let expires_at = get_current_timestamp() + expires_in
  
  AuthConfig(
    token_type: OAuth2,
    token_value: token,
    refresh_url: option.Some(refresh_url),
    scopes: ["read", "write"],
    expires_at: option.Some(expires_at),
  )
}

/// Scope constants

pub const read_scope = "read"
pub const write_scope = "write"
pub const admin_scope = "admin"
pub const package_publish_scope = "package:publish"
pub const package_delete_scope = "package:delete"