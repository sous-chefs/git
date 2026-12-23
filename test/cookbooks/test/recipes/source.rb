# frozen_string_literal: true

apt_update 'update apt cache' if platform_family?('debian')

package 'ca-certificates'

git_client 'source' do
  source_manpages true
  source_tls_backend 'openssl' if platform?('ubuntu')
  source_make_flags 'NO_TCLTK' => 1
  action :install_from_source
end

# Reproduce a distribution install between the two source converges.
git_client 'distribution' if platform?('ubuntu')
