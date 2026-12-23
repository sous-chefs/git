# frozen_string_literal: true

require 'shellwords'

provides :git_config
unified_mode true

property :key, String, name_property: true
property :value, [String, Array]
property :unset_value, String, desired_state: false
property :scope, String, equal_to: %w(local global system file worktree), default: 'global', desired_state: false
property :config_file, String, desired_state: false
property :path, String, desired_state: false
property :user, String, desired_state: false
property :group, String, desired_state: false
property :password, String, desired_state: false, sensitive: true
property :options, String, desired_state: false

default_action :set

action :set do
  desired = new_resource.value
  raise ArgumentError, 'git_config value is required for action :set' if desired.nil?

  if desired.is_a?(Array)
    raise ArgumentError, 'Provide a nonempty list of strings or use :unset' unless !desired.empty? && desired.all?(String)
    raise ArgumentError, 'Options are only supported with scalar values' if new_resource.options

    unless current_values == desired
      write_config('replace', '--replace-all', '--', new_resource.key, desired.first)
      desired.drop(1).each_with_index do |item, index|
        write_config("append #{index + 1}", '--add', '--', new_resource.key, item)
      end
    end
  else
    flags = Shellwords.split(new_resource.options.to_s)
    values = current_values
    matches = if flags.include?('--add')
                values.include?(desired)
              elsif flags.include?('--replace-all')
                values == [desired]
              else
                values.last == desired
              end
    write_config('set', *flags, '--', new_resource.key, desired) unless matches
  end
end

action :unset do
  target = new_resource.unset_value
  if target
    if current_values.include?(target)
      write_config('unset', '--unset-all', '--', new_resource.key, "^#{Regexp.escape(target)}$")
    end
  elsif !current_values.empty?
    write_config('unset', '--unset-all', '--', new_resource.key)
  end
end

action_class do
  def config_command
    args = ['git', 'config', "--#{new_resource.scope}"]
    if new_resource.scope == 'file'
      file = new_resource.config_file
      raise ArgumentError, 'config_file is required for file scope' if file.to_s.empty?
      file = ::File.join(::Dir.home(new_resource.user), file[2..]) if file.start_with?('~/', '~\\')
      args << file
    end
    args
  end

  def read_config(*args)
    result = Mixlib::ShellOut.new(*args,
                                 user: new_resource.user, group: new_resource.group, password: new_resource.password,
                                 cwd: new_resource.path, env: cmd_env, returns: [0, 1])
    result.run_command
    result.error!
    result
  end

  def current_values
    if new_resource.scope == 'worktree'
      raise ArgumentError, 'path is required for worktree scope' if new_resource.path.to_s.empty?

      enabled = read_config('git', 'config', '--local', '--bool', '--get', 'extensions.worktreeConfig')
      unless enabled.stdout.strip == 'true'
        raise ArgumentError, 'Enable extensions.worktreeConfig in the shared repository before using worktree scope'
      end
    end
    result = read_config(*config_command, '--null', '--get-all', '--', new_resource.key)
    return [] if result.exitstatus == 1

    result.stdout.split("\0", -1)[0...-1]
  end

  def write_config(operation, *args)
    command_args = config_command + args
    execute "git config #{operation} #{new_resource.name}" do
      command command_args
      cwd new_resource.path
      user new_resource.user
      group new_resource.group
      password new_resource.password
      environment cmd_env
    end
  end

  def cmd_env
    new_resource.user ? { 'USER' => new_resource.user, 'HOME' => ::Dir.home(new_resource.user) } : nil
  end
end
