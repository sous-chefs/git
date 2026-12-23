# frozen_string_literal: true

provides :git_include
unified_mode true

property :include_path, String, name_property: true
property :condition, String
property :scope, String, equal_to: %w(local global system file worktree), default: 'global'
property :config_file, String
property :path, String
property :user, String
property :group, String
property :password, String, sensitive: true

default_action :create

action :create do
  manage_include(:set)
end

action :delete do
  manage_include(:unset)
end

action_class do
  def manage_include(operation)
    condition = new_resource.condition
    config_key = condition ? "includeIf.#{condition}.path" : 'include.path'
    git_config "include #{new_resource.name}" do
      key config_key
      scope new_resource.scope
      config_file new_resource.config_file if new_resource.config_file
      path new_resource.path if new_resource.path
      user new_resource.user if new_resource.user
      group new_resource.group if new_resource.group
      password new_resource.password if new_resource.password
      if operation == :set
        value new_resource.include_path
        options '--add'
      else
        unset_value new_resource.include_path
      end
      action operation
    end
  end
end
