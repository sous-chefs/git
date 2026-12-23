# frozen_string_literal: true

require_relative '../../spec_helper'

describe 'git_config' do
  step_into :git_config
  platform 'ubuntu', '24.04'

  let(:output) { '' }
  let(:shellout) { instance_double(Mixlib::ShellOut, stdout: output, run_command: nil, error!: nil, exitstatus: output.empty? ? 1 : 0) }

  before do
    allow(Mixlib::ShellOut).to receive(:new).and_return(shellout)
  end

  context 'with worktree scope' do
    recipe do
      git_config 'user.email' do
        scope 'worktree'
        path '/tmp/linked checkout'
        value 'dev@example.org'
      end
    end

    it 'refuses to write shared config without the extension' do
      expect { chef_run }.to raise_error(/Enable extensions.worktreeConfig/)
    end

    it 'uses the same checkout for reading and writing' do
      enabled = instance_double(Mixlib::ShellOut, stdout: "true\n", run_command: nil, error!: nil)
      allow(Mixlib::ShellOut).to receive(:new).with(*%w(git config --local --bool --get extensions.worktreeConfig), hash_including(cwd: '/tmp/linked checkout')).and_return(enabled)
      is_expected.to run_execute('git config set user.email').with(command: %w(git config --worktree -- user.email dev@example.org), cwd: '/tmp/linked checkout')
      expect(Mixlib::ShellOut).to have_received(:new).with(*%w(git config --worktree --null --get-all -- user.email), hash_including(cwd: '/tmp/linked checkout'))
    end
  end

  context 'set a global value' do
    recipe do
      git_config 'user.name' do
        value 'Jane Doe'
      end
    end

    it { is_expected.to run_execute('git config set user.name').with(command: ['git', 'config', '--global', '--', 'user.name', 'Jane Doe']) }
  end

  context 'adding one value that is already present' do
    let(:output) { "first\0second\0" }

    recipe do
      git_config 'remote.origin.fetch' do
        value 'first'
        options '--add'
      end
    end

    it { is_expected.not_to run_execute('git config set remote.origin.fetch') }
  end

  context 'unset a system value' do
    let(:output) { "Jane\0" }

    recipe do
      git_config 'user.name' do
        scope 'system'
        action :unset
      end
    end

    it { is_expected.to run_execute('git config unset user.name').with(command: %w(git config --system --unset-all -- user.name)) }
  end

  context 'manage an ordered list in a file belonging to another user' do
    before do
      allow(::Dir).to receive(:home).and_call_original
      allow(::Dir).to receive(:home).with('jane').and_return('/home/jane')
    end

    recipe do
      git_config 'remote.origin.fetch' do
        scope 'file'
        config_file '~/Git Config'
        user 'jane'
        value %w(first second)
      end
    end

    it 'uses the same home and file path for reads and writes' do
      prefix = ['git', 'config', '--file', '/home/jane/Git Config']
      is_expected.to run_execute('git config replace remote.origin.fetch').with(command: prefix + %w(--replace-all -- remote.origin.fetch first))
      is_expected.to run_execute('git config append 1 remote.origin.fetch').with(command: prefix + %w(--add -- remote.origin.fetch second))
      expect(Mixlib::ShellOut).to have_received(:new).with(*prefix, '--null', '--get-all', '--', 'remote.origin.fetch', hash_including(user: 'jane'))
    end

    context 'when the list matches' do
      let(:output) { "first\0second\0" }

      it { is_expected.not_to run_execute('git config replace remote.origin.fetch') }
      it { is_expected.not_to run_execute('git config append 1 remote.origin.fetch') }
    end

    context 'when the list has stale values' do
      let(:output) { "first\0second\0third\0" }

      it { is_expected.to run_execute('git config replace remote.origin.fetch') }
    end
  end
end
