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
| `package_name` | String | platform default | Package name for package installs. |
| `package_version` | String | `nil` | Package version for package installs. |
| `package_action` | Symbol | `:install` | Action passed to the package resource during `:install`. |
| `source_checksum` | String | Git 2.54.0 tarball checksum | Required for custom URLs or versions. |
| `source_manpages` | Boolean | `false` | Install matching kernel.org manual pages in `<source_prefix>/share/man`. |
| `source_manpages_checksum` | String | Git 2.54.0 manuals checksum | Required for other versions when installing manuals. |
| `source_prefix` | String | `'/usr/local'` | Prefix used by `make install`. |
| `source_url` | String | kernel.org source tarball URL for `source_version` | Source tarball URL. |
| `source_use_pcre` | true, false | `false` | Build Git with PCRE support. |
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

### Source install

```ruby
git_client 'source' do
  source_version '2.54.0'
  action :install_from_source
end
```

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
