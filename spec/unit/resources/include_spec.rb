# frozen_string_literal: true

require_relative '../../spec_helper'

describe 'git_include' do
  platform 'ubuntu', '24.04'
  step_into :git_include, :git_config

  let(:output) { '' }

  before do
    shellout = instance_double(Mixlib::ShellOut, stdout: output, run_command: nil, error!: nil, exitstatus: output.empty? ? 1 : 0)
    allow(Mixlib::ShellOut).to receive(:new).and_return(shellout)
  end

  context 'adding an unconditional include' do
    recipe do
      git_include 'shared.conf'
    end

    it { is_expected.to run_execute('git config set include shared.conf').with(command: %w(git config --global --add -- include.path shared.conf)) }

    context 'when already included' do
      let(:output) { "shared.conf\0other.conf\0" }

      it { is_expected.not_to run_execute('git config set include shared.conf') }
    end
  end

  context 'removing a conditional include' do
    recipe do
      git_include 'work' do
        include_path 'a.conf'
        condition 'gitdir:~/Team Projects/'
        scope 'file'
        config_file '/tmp/my config'
        action :delete
      end
    end

    let(:output) { "a.conf\0abconf\0" }

    it 'targets only the selected literal path' do
      is_expected.to run_execute('git config unset include work').with(command: ['git', 'config', '--file', '/tmp/my config', '--unset-all', '--', 'includeIf.gitdir:~/Team Projects/.path', '^a\.conf$'])
    end
  end
end
