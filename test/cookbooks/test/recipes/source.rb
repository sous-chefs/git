# frozen_string_literal: true

apt_update 'update apt cache' if platform_family?('debian')

package 'ca-certificates'

git_client 'source' do
  source_manpages true
  action :install_from_source
end
