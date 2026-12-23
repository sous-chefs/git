# git_config

The `git_config` resource manages the configuration of Git client on a machine.

## Actions

| Action | Description |
|--------|-------------|
| `:set` | Sets a Git config key to the requested value. Default. |
| `:unset` | Removes all values for a Git config key in the requested scope. |

## Properties

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `key` | String | name property | Git configuration key. |
| `value` | String, Array | `nil` | Git configuration value. Required for `:set`. |
| `unset_value` | String | `nil` | Limit `:unset` to entries matching this literal value. |
| `scope` | String | `'global'` | Config scope: `local`, `global`, `system`, `worktree`, or `file`. |
| `config_file` | String | `nil` | Config file used with `scope 'file'`. |
| `path` | String | `nil` | Working directory for local config operations. |
| `user` | String | `nil` | User for the git config command. |
| `group` | String | `nil` | Group for the git config command. |
| `password` | String | `nil` | Password for Windows elevated execution. Sensitive. |
| `options` | String | `nil` | Additional options for scalar values, such as `--add`. |

## Examples

### Set a system value

```ruby
git_config 'url.https://github.com/.insteadOf' do
  value 'git://github.com/'
  scope 'system'
  options '--add'
end
```

### Unset a global value

```ruby
git_config 'user.name' do
  action :unset
end
```

### Manage ordered values

An array manages the complete list, including order. Use `:unset` to remove all
entries. Use a scalar with `options '--add'` to preserve other entries and
append a missing value. Home-relative paths use the selected user's home.

```ruby
git_config 'remote.origin.fetch' do
  scope 'file'
  config_file '~/Git Config'
  user 'jane'
  value ['+refs/heads/*:refs/remotes/origin/*', '+refs/tags/*:refs/tags/*']
end
```

### Set a worktree value

Use a Git version with worktree configuration support and enable
`extensions.worktreeConfig` in the shared repository first. The resource
requires `path` and refuses to fall back to a shared configuration.

```ruby
git_config 'user.email' do
  scope 'worktree'
  path '/srv/checkouts/release'
  value 'release@example.org'
end
```
