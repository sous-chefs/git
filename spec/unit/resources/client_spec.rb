# frozen_string_literal: true

require_relative '../../spec_helper'

describe 'git_client' do
  step_into :git_client

  context 'on ubuntu' do
    platform 'ubuntu', '24.04'

    recipe do
      git_client 'default'
    end

    it { is_expected.to install_package('default :install git').with(package_name: 'git') }
  end

  context 'from source on ubuntu' do
    platform 'ubuntu', '24.04'

    recipe do
      git_client 'source' do
        source_version '2.54.0'
        action :install_from_source
      end
    end

    it { is_expected.to install_build_essential('install compilation tools for git') }
    it { is_expected.to install_package(%w(libcurl4-gnutls-dev libexpat1-dev gettext libz-dev libssl-dev)) }
    it { is_expected.to install_with_make_ark('git') }
    it { is_expected.not_to run_execute('install Git manuals in /usr/local/share/man') }
  end

  context 'with custom build settings' do
    platform 'ubuntu', '24.04'

    recipe do
      git_client 'source' do
        source_tls_backend 'openssl'
        source_make_flags 'NO_TCLTK' => 1, 'CFLAGS' => '-O2 -g'
        action :install_from_source
      end
    end

    it { is_expected.to install_package(%w(libcurl4-openssl-dev libexpat1-dev gettext libz-dev libssl-dev)) }
    it { is_expected.to install_with_make_ark('git').with(make_opts: ['prefix=/usr/local', 'CFLAGS=-O2\\ -g', 'NO_TCLTK=1']) }
  end

  context 'with source manuals' do
    platform 'ubuntu', '24.04'

    recipe do
      git_client 'source' do
        source_manpages true
        source_prefix '/opt/tools'
        action :install_from_source
      end
    end

    it { is_expected.to create_directory('/opt/tools/share/man') }
    it { is_expected.to create_remote_file(/git-manpages-2.54.0.tar.gz/).with(checksum: '2d0950c3dd3346f1072e5791ac308961639828f2b6ba91927e64fed97a1bd550') }
  end

  context 'with a separate mirror for manual pages' do
    platform 'ubuntu', '24.04'

    recipe do
      git_client 'source' do
        source_manpages true
        source_manpages_url 'https://mirror.example.org/git-docs.tar.gz'
        source_manpages_checksum 'b' * 64
        action :install_from_source
      end
    end

    it { is_expected.to create_remote_file(/git-manpages-2.54.0.tar.gz/).with(source: ['https://mirror.example.org/git-docs.tar.gz'], checksum: 'b' * 64) }
  end

  context 'on macos' do
    platform 'mac_os_x', '12'

    recipe do
      git_client 'default'
    end

    it { is_expected.to install_package('default :install git').with(package_name: 'git', options: nil) }
  end

  context 'with Homebrew overwrite enabled' do
    platform 'mac_os_x', '12'

    recipe do
      git_client 'mac' do
        macos_overwrite true
      end
    end

    it { is_expected.to install_package('mac :install git').with(options: ['--overwrite']) }
  end

  context 'on openSUSE with an exact package release' do
    platform 'opensuse'

    recipe do
      git_client 'pinned' do
        package_version '2.51.0-150600.3.15.1'
        macos_overwrite true
      end
    end

    it { is_expected.to install_package('pinned :install git').with(package_name: 'git', version: '2.51.0-150600.3.15.1', options: nil) }
  end

  context 'on windows' do
    platform 'windows', '2022'

    recipe do
      git_client 'default' do
        windows_package_checksum 'abc123'
        windows_architecture 'arm64'
        windows_package_version '2.53.0'
      end
    end

    before do
      allow(File).to receive(:exist?).and_call_original
      allow(File).to receive(:exist?).with('C:\Program Files\Git\Cmd\git.exe').and_return(true)
    end

    it { is_expected.to install_windows_package('Git version 2.53.0').with(version: '2.53.0', source: 'https://github.com/git-for-windows/git/releases/download/v2.53.0.windows.1/Git-2.53.0-arm64.exe') }
    it { is_expected.to run_ruby_block('Add Git Path') }
    it { is_expected.to add_windows_path('C:\\Program Files\\Git\\Cmd') }
  end

  context 'on Windows without a version pin' do
    platform 'windows', '2022'

    recipe do
      git_client 'default' do
        windows_architecture '64'
      end
    end

    before do
      allow(File).to receive(:exist?).and_call_original
      allow(File).to receive(:exist?).with('C:\Program Files\Git\Cmd\git.exe').and_return(installed)
    end

    context 'when Git is already installed' do
      let(:installed) { true }

      it { is_expected.not_to install_windows_package('Git version 2.54.0') }
      it { is_expected.to add_windows_path('C:\Program Files\Git\Cmd') }
    end

    context 'for a fresh installation' do
      let(:installed) { false }

      it { is_expected.to install_windows_package('Git version 2.54.0').with(version: '2.54.0') }
    end
  end

  context 'remove on ubuntu' do
    platform 'ubuntu', '24.04'

    recipe do
      git_client 'default' do
        action :remove
      end
    end

    it { is_expected.to remove_package('default :remove git').with(package_name: 'git') }
  end
end
