//// Archive handling: decompress a `.tgz` (gzip'd tarball) into its member
//// files, entirely in memory. Backed by Erlang's `zlib` and `erl_tar`.

import gleam/list
import gleam/result

pub type ArchiveError {
  GunzipError(String)
  UntarError(String)
}

/// A single extracted file: its path within the archive and its raw bytes.
pub type ArchiveEntry {
  ArchiveEntry(name: String, data: BitArray)
}

@external(erlang, "archive_ffi", "gunzip")
fn ffi_gunzip(data: BitArray) -> Result(BitArray, String)

@external(erlang, "archive_ffi", "untar_memory")
fn ffi_untar(data: BitArray) -> Result(List(#(String, BitArray)), String)

/// Gzip-decompress a binary.
pub fn gunzip(data: BitArray) -> Result(BitArray, ArchiveError) {
  ffi_gunzip(data) |> result.map_error(GunzipError)
}

/// Extract a tar binary into its member entries.
pub fn untar(data: BitArray) -> Result(List(ArchiveEntry), ArchiveError) {
  ffi_untar(data)
  |> result.map_error(UntarError)
  |> result.map(fn(pairs) {
    list.map(pairs, fn(pair) { ArchiveEntry(pair.0, pair.1) })
  })
}

/// Decompress and extract a `.tgz` in one step.
pub fn extract_tgz(data: BitArray) -> Result(List(ArchiveEntry), ArchiveError) {
  use tar <- result.try(gunzip(data))
  untar(tar)
}
