# frozen_string_literal: true

module Jumbotron
  module Adapters
    module Espn
      module NflHelpers
        module Lifecycle
          # Add a status only from a real ESPN response, with that response as a
          # fixture. A status missing here skips its game and is reported.
          MAP = {
            "STATUS_SCHEDULED" => "scheduled",
            "STATUS_IN_PROGRESS" => "in_progress",
            "STATUS_END_PERIOD" => "in_progress",
            "STATUS_HALFTIME" => "in_progress",
            "STATUS_FINAL" => "completed",
            "STATUS_POSTPONED" => "postponed",
            "STATUS_CANCELED" => "cancelled",
            "STATUS_CANCELLED" => "cancelled"
          }.freeze

          module_function

          def call(type_name)
            key = type_name.to_s
            mapped = MAP[key]
            raise UnknownStatusError.new(key, provider: "ESPN") if mapped.nil?

            mapped
          end
        end
      end
    end
  end
end
