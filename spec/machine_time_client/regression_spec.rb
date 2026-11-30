require 'spec_helper'
require 'open3'
require 'rbconfig'

RSpec.describe 'machine_time_client regressions' do
  it 'builds action paths for start, stop and current_session' do
    %w[start stop current_session].each do |action|
      expect(MachineTimeClient::Machine.action_path(1, action)).to eq("/machine/machines/1/#{action}.json")
    end
  end

  it 'prints ordinary warnings without recursion and hides gem warnings' do
    root = File.expand_path('../..', __dir__)
    script = <<~'RUBY_CODE'
      require 'machine_time_client'
      Warning.warn("diagnostic\n")
      warn "kernel warn"
      Warning.warn("hidden from gems\n")
      if Gem::Version.new(RUBY_VERSION) >= Gem::Version.new('3.0')
        Warning[:deprecated] = true
        Warning.warn("keyword diagnostic\n", category: :deprecated)
        Warning.warn("hidden keyword from gems\n", category: :deprecated)
      end
    RUBY_CODE
    _, stderr, status = Open3.capture3(RbConfig.ruby, '-I', File.join(root, 'lib'), '-e', script, chdir: root)
    expect(status.success?).to be(true), stderr
    expect(stderr).to include("diagnostic\n", "kernel warn\n")
    expect(stderr).not_to include('hidden from gems', 'hidden keyword from gems')
    if Gem::Version.new(RUBY_VERSION) >= Gem::Version.new('3.0')
      expect(stderr).to include("keyword diagnostic\n")
    end
  end
end
