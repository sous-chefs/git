# frozen_string_literal: true

control 'git-source-01' do
  impact 1.0
  title 'Git is installed from source'

  describe file('/usr/local/share/man/man1/git.1') do
    it { should be_file }
  end

  describe command('/usr/local/bin/git --version') do
    its('exit_status') { should eq 0 }
    its('stdout') { should match /^git version 2\.54\.0$/ }
  end
end

if os.name == 'ubuntu'
  describe command('/usr/bin/git --version') do
    its('exit_status') { should eq 0 }
  end

  describe command('ldd /usr/local/libexec/git-core/git-remote-http') do
    its('stdout') { should match /libcurl\.so/ }
    its('stdout') { should match /libssl\.so/ }
  end
end
