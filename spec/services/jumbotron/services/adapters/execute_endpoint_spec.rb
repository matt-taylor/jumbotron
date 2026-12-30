# frozen_string_literal: true

RSpec.describe Jumbotron::Services::Adapters::ExecuteEndpoint do
  after { Jumbotron::Clients.reset_providers! }

  let(:fixture_root) { Jumbotron::Engine.root.join("spec/fixtures/espn/nfl") }
  let(:observed_at) { Time.utc(2026, 8, 12, 12, 0, 0) }

  before { Jumbotron::Adapters::Espn::Nfl.register! unless Jumbotron::Adapters::Espn::Nfl.registered? }

  it "returns SyncInput from a successful teams acquire/transform" do
    transport = Jumbotron::SpecSupport::FakeTransport.new do |_request|
      CommandTower::Clients::Transport::Response.build(
        status: 200,
        body: fixture_root.join("teams.json").read,
        duration_ms: 1
      )
    end
    Jumbotron::Clients.seed_provider!(:espn, Jumbotron::Clients::Espn.new(transport: transport))

    result = described_class.call(
      adapter: Jumbotron::Adapters::Espn::Nfl,
      endpoint: :teams,
      observed_at: observed_at
    )

    expect(result).to be_success
    expect(result.data[:sync_input]).to be_a(Jumbotron::Canonical::SyncInput)
    expect(result.data[:sync_input].teams).not_to be_empty
  end

  it "maps acquisition failure to AcquisitionFailedError" do
    transport = Jumbotron::SpecSupport::FakeTransport.new do |_request|
      CommandTower::Clients::Transport::Response.build(
        status: 500,
        body: '{"message":"boom"}',
        duration_ms: 1
      )
    end
    Jumbotron::Clients.seed_provider!(:espn, Jumbotron::Clients::Espn.new(transport: transport))

    result = described_class.call(
      adapter: Jumbotron::Adapters::Espn::Nfl,
      endpoint: :scoreboard,
      observed_at: observed_at
    )

    expect(result).to be_failure
    expect(result.errors.first.code).to eq("acquisition_failed")
  end

  context "when one game has an unknown ESPN status" do
    include Jumbotron::SpecSupport::EspnScoreboardOverlay

    before do
      body = espn_scoreboard_with_statuses(0 => espn_unknown_status)
      transport = Jumbotron::SpecSupport::FakeTransport.new do |_request|
        CommandTower::Clients::Transport::Response.build(status: 200, body: body, duration_ms: 1)
      end
      Jumbotron::Clients.seed_provider!(:espn, Jumbotron::Clients::Espn.new(transport: transport))
      allow(CommandTower::Events).to receive(:publish).and_call_original
    end

    subject(:result) do
      described_class.call(adapter: Jumbotron::Adapters::Espn::Nfl, endpoint: :scoreboard, observed_at: observed_at)
    end

    it "succeeds with the other games" do
      expect(result).to be_success
      expect(result.data[:sync_input].games.size).to eq(15)
    end

    it "reports the skipped game as an error log line" do
      result

      expect(CommandTower::Events).to have_received(:publish).with(
        hash_including(
          category: :log,
          name: :error,
          payload: {
            message: "jumbotron.sync.game_skipped adapter=espn_nfl endpoint=scoreboard " \
                     "game=[espn:event:401772510, espn:competition:401772510] " \
                     'reason=unsupported ESPN status: "STATUS_NEVER_SEEN_BEFORE"'
          }
        )
      ).once
    end
  end
end
