# frozen_string_literal: true

module Jumbotron
  module SpecSupport
    module EspnScoreboardOverlay
      def espn_scoreboard_with_status(status_file)
        root = Jumbotron::Engine.root.join("spec/fixtures/espn/nfl")
        payload = JSON.parse(root.join("scoreboard_2025_w1.json").read)
        payload["events"].first["competitions"].first["status"] =
          JSON.parse(root.join("progress", status_file).read)
        payload.to_json
      end

      # Week 1 scoreboard with chosen events' statuses replaced.
      # overrides: { event_index => status fixture file name, or a status Hash }
      def espn_scoreboard_with_statuses(overrides)
        root = Jumbotron::Engine.root.join("spec/fixtures/espn/nfl")
        payload = JSON.parse(root.join("scoreboard_2025_w1.json").read)
        overrides.each do |index, status|
          status = JSON.parse(root.join("progress", status).read) if status.is_a?(String)
          payload.dig("events", index, "competitions", 0)["status"] = status
        end
        payload.to_json
      end

      # Not a real ESPN status: stands in for whatever ESPN sends that we have never seen.
      def espn_unknown_status
        {
          "clock" => 0, "displayClock" => "0:00", "period" => 4,
          "type" => {
            "id" => "999", "name" => "STATUS_NEVER_SEEN_BEFORE", "state" => "post", "completed" => true,
            "description" => "Never Seen Before", "detail" => "Never Seen Before", "shortDetail" => "Never Seen"
          }
        }
      end
    end
  end
end
