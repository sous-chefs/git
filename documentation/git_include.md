# git_include

Manage one include path in a Git configuration file. The default action
`:create` appends a missing include. Use `:delete` to remove matching entries
and preserve other paths under the same condition. Git resolves relative
include paths from the containing file.

```ruby
git_include '~/.gitconfig.shared'

git_include 'work projects' do
  include_path '~/.gitconfig.work'
  condition 'gitdir:~/work/'
end
```

The resource name supplies `include_path` unless overridden. Omit `condition`
for an unconditional include. Conditional patterns use Git's `includeIf`
syntax and require support in the installed Git version.

The `scope` defaults to `global`. As with [git_config](git_config.md), set
`config_file` for `file` scope or `path` for a `local` or `worktree` working directory. Worktree scope requires `extensions.worktreeConfig`.
Optional `user`, `group` and sensitive `password` control command execution.
