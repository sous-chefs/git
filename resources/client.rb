# frozen_string_literal: true

provides :git_client
unified_mode true

property :package_name, String
property :package_version, String
property :package_action, Symbol, default: :install

property :source_checksum, String
property :source_manpages, [true, false], default: false
property :source_manpages_checksum, String, regex: /\A[0-9a-f]{64}\z/
property :source_prefix, String, default: '/usr/local'
property :source_url, String
property :source_use_pcre, [true, false], default: false
property :source_version, String, default: '2.54.0'

property :windows_architecture, String, equal_to: %w(32 64 arm64), default: lazy { GitCookbook::Helpers.windows_architecture_for(node['kernel']['machine']) }
property :windows_display_name, String
property :windows_package_url, String
property :windows_package_checksum, String
property :windows_package_version, String

default_action :install

action_class do
  include GitCookbook::Helpers
end

action :install do
  if platform_family?('windows')
    windows_package parsed_windows_display_name do
      source parsed_windows_package_url
      checksum parsed_windows_package_checksum if parsed_windows_package_checksum
      version parsed_windows_package_version
      installer_type :inno
      not_if { keep_existing_windows_git? }
    end

    windows_path windows_git_path

    ruby_block 'Add Git Path' do
      block do
        ENV['PATH'] = [ENV['PATH'], windows_git_path].compact.join(';')
      end
      not_if { windows_path_configured? }
    end
  else
    package "#{new_resource.name} :install #{parsed_package_name}" do
      package_name parsed_package_name
      version new_resource.package_version
      options '--override' if platform?('mac_os_x')
      action new_resource.package_action
    end
  end
end

action :install_from_source do
  raise "source install is not supported on #{node['platform']}" unless platform_family?('rhel', 'suse', 'fedora', 'debian', 'amazon')

  archive_checksum = parsed_source_checksum
  manual_checksum = parsed_manpages_checksum if new_resource.source_manpages

  build_essential 'install compilation tools for git'

  package source_build_packages

  ark 'git' do
    url parsed_source_url
    extension 'tar.gz'
    version new_resource.source_version
    checksum archive_checksum
    make_opts source_make_opts
    action :install_with_make
  end

  if new_resource.source_manpages
    destination = ::File.join(new_resource.source_prefix, 'share', 'man')
    archive = ::File.join(Chef::Config[:file_cache_path], "git-manpages-#{new_resource.source_version}.tar.gz")
    directory destination do
      recursive true
    end

    remote_file archive do
      source "https://mirrors.edge.kernel.org/pub/software/scm/git/git-manpages-#{new_resource.source_version}.tar.gz"
      checksum manual_checksum
    end

    marker = ::File.join(destination, '.git-manpages-checksum')
    execute "install Git manuals in #{destination}" do
      command ['tar', '-xzf', archive, '-C', destination, '--no-same-owner', '--no-overwrite-dir']
      not_if { ::File.file?(::File.join(destination, 'man1/git.1')) && ::File.file?(marker) && ::File.read(marker) == manual_checksum }
    end

    file marker do
      content manual_checksum
    end
  end
end

action :remove do
  if platform_family?('windows')
    windows_package parsed_windows_display_name do
      action :remove
    end

    windows_path windows_git_path do
      action :remove
    end
  else
    package "#{new_resource.name} :remove #{parsed_package_name}" do
      package_name parsed_package_name
      action :remove
    end
  end
end
