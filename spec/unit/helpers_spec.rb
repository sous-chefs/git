# frozen_string_literal: true

require_relative '../spec_helper'
require_relative '../../libraries/helpers'

describe GitCookbook::Helpers do
  subject(:helper) do
    Class.new do
      include GitCookbook::Helpers

      attr_accessor :node, :new_resource

      def platform?(platform)
        node['platform'] == platform
      end
    end.new
  end

  let(:resource) do
    Struct.new(
      :package_name,
      :package_version,
      :source_url,
      :source_checksum,
      :source_version,
      :source_prefix,
      :source_use_pcre,
      :windows_display_name,
      :windows_package_version,
      :windows_package_url,
      :windows_package_checksum,
      :windows_architecture,
      :source_manpages_url,
      :source_manpages_checksum
    ).new(nil, nil, nil, nil, '2.54.0', '/usr/local', false, nil, '2.54.0', nil, nil, '64')
  end

  before do
    helper.node = { 'platform' => 'ubuntu', 'platform_family' => 'debian', 'kernel' => { 'machine' => 'x86_64' } }
    helper.new_resource = resource
  end

  it 'defaults to the git package' do
    expect(helper.parsed_package_name).to eq('git')
  end

  it 'builds the default source URL from the version' do
    expect(helper.parsed_source_url).to eq('https://mirrors.edge.kernel.org/pub/software/scm/git/git-2.54.0.tar.gz')
  end

  it 'only defaults the source checksum for the stock archive' do
    expect(helper.parsed_source_checksum).to start_with('45e81076')
    resource.source_url = 'https://example.org/git.tar.gz'
    expect { helper.parsed_source_checksum }.to raise_error(ArgumentError, /source_checksum/)
    resource.source_checksum = 'a' * 64
    expect(helper.parsed_source_checksum).to eq('a' * 64)
  end

  it 'requires a checksum when overriding the manual mirror' do
    expect(helper.parsed_manpages_url).to eq('https://mirrors.edge.kernel.org/pub/software/scm/git/git-manpages-2.54.0.tar.gz')
    resource.source_manpages_url = 'https://mirror.example.org/git-docs.tar.gz'
    expect { helper.parsed_manpages_checksum }.to raise_error(ArgumentError, /source_manpages_checksum/)
  end

  it 'requires separate checksums for other versions' do
    resource.source_version = '2.53.0'
    expect { helper.parsed_source_checksum }.to raise_error(ArgumentError, /source_checksum/)
    expect { helper.parsed_manpages_checksum }.to raise_error(ArgumentError, /source_manpages_checksum/)
    resource.source_manpages_checksum = 'b' * 64
    expect(helper.parsed_manpages_checksum).to eq('b' * 64)
  end

  it 'builds the Windows installer URL from properties' do
    expect(helper.parsed_windows_package_url).to eq('https://github.com/git-for-windows/git/releases/download/v2.54.0.windows.1/Git-2.54.0-64-bit.exe')
  end

  it 'maps Windows kernel machine names to installers' do
    %w(ARM64 aarch64).each { |arch| expect(described_class.windows_architecture_for(arch)).to eq('arm64') }
    %w(x86_64 AMD64 x64).each { |arch| expect(described_class.windows_architecture_for(arch)).to eq('64') }
    expect(described_class.windows_architecture_for('i386')).to eq('32')
  end

  it 'recognizes case and slash variants of the process path' do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with('PATH').and_return('C:/Tools;c:/program files/git/cmd/')
    expect(helper.windows_path_configured?).to be(true)
    allow(ENV).to receive(:[]).with('PATH').and_return('C:/Tools')
    expect(helper.windows_path_configured?).to be(false)
  end
end
