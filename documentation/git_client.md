# git_client

The `git_client` resource manages the installation of a Git client on a machine.

`Note`: on macOS systems homebrew must first be installed on the system before running this resource. Prior to version 9.0 of this cookbook homebrew was automatically installed.

## Actions

| Action | Description |
|--------|-------------|
| `:install` | Installs Git from the platform package provider or Git for Windows installer. Default. |
| `:install_from_source` | Builds and installs Git from source on supported Linux platforms. |
| `:remove` | Removes the package or Windows package and Windows PATH entry. |

## Properties

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `macos_overwrite` | Boolean | `false` | Allow Homebrew to overwrite conflicting files when linking Git during installation. |
| `package_name` | String | platform default | Package name for package installs. |
| `package_version` | String | `nil` | Package version for package installs. |
| `package_action` | Symbol | `:install` | Action passed to the package resource during `:install`. |
| `source_checksum` | String | Git 2.54.0 tarball checksum | Required for custom URLs or versions. |
| `source_manpages` | Boolean | `false` | Install matching kernel.org manual pages in `<source_prefix>/share/man`. |
| `source_manpages_url` | String | kernel.org manual archive for `source_version` | Override the manual tar.gz URL independently of `source_url`. The archive should contain `man1/git.1` at the top level. |
| `source_manpages_checksum` | String | Git 2.54.0 manuals checksum | Required for custom manual URLs or other versions when `source_manpages` is true. |
| `source_prefix` | String | `'/usr/local'` | Prefix used by `make install`. |
| `source_url` | String | kernel.org source tarball URL for `source_version` | Source tarball URL. |
| `source_use_pcre` | true, false | `false` | Build Git with PCRE support. |
| `source_tls_backend` | String | `default` | Debian and Ubuntu accept `gnutls` (default) or `openssl` for libcurl. Other platforms use their distribution default. |
| `source_make_flags` | Hash | `{}` | Additional uppercase make variables for both compilation and installation. |
| `source_version` | String | `'2.54.0'` | Git source version to build. |
| `windows_architecture` | String | detected from kernel machine | Windows installer architecture: `32`, `64`, or `arm64`. |
| `windows_display_name` | String | `"Git version <version>"` | Display name used by `windows_package`. |
| `windows_package_url` | String | Git for Windows release URL | Installer URL. |
| `windows_package_checksum` | String | `nil` | Optional installer checksum. |
| `windows_package_version` | String | `nil` | Request a specific Git for Windows version. Fresh installs default to 2.54.0. |

## Examples

### Package install

```ruby
git_client 'default'
```

### Pinning openSUSE packages

Use `zypper search -s -x git` to find an available binary package for the target
architecture. Pass the complete version and release to `package_version`, for
example `'2.51.0-150600.3.15.1'` when listed. A missing version produces a
Zypper provider error. Leave the property unset to follow the repository.

### Source install

```ruby
git_client 'source' do
  source_version '2.54.0'
  action :install_from_source
end
```

### Custom source builds

```ruby
git_client 'custom' do
  source_make_flags 'NO_TCLTK' => 1, 'CFLAGS' => '-O2 -g'
  source_tls_backend 'openssl'
  action :install_from_source
end
```

Switching the libcurl development package may replace another development
package. The choice affects Git HTTP transport. Use `source_use_pcre` for PCRE.
Builds track their flags, dependencies and archive in the installation prefix.
A separate distribution package on PATH leaves this source installation intact.

### Windows install

ARM64 and AArch64 select the ARM installer automatically. An explicit architecture takes precedence.
Omit `windows_package_version` to keep an existing installation. Set it explicitly to request a version change.
The machine PATH and current Chef process PATH are managed independently.

```ruby
git_client 'default' do
  windows_package_version '2.54.0'
  windows_architecture '64'
end
```
