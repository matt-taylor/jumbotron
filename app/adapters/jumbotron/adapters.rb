# frozen_string_literal: true

module Jumbotron
  module Adapters
    class RegistrationError < StandardError; end
    class TransformError < StandardError; end

    # A provider game status the adapter has no mapping for. The game it
    # belongs to is skipped and reported; the rest of the update carries on.
    class UnknownStatusError < TransformError
      attr_reader :status

      def initialize(status, provider:)
        @status = status
        super("unsupported #{provider} status: #{status.inspect}")
      end
    end

    class ConfigurationError < StandardError; end
    class UnknownPolicyError < StandardError; end
    class UnknownDiscoveryError < StandardError; end
  end
end
