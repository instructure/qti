module Qti
  module V1
    module Models
      module Numerics
        class ExactMatch < ScoringBase
          PLAIN_EQUAL_ATTRIBUTES = %w[respident index case].freeze

          def scoring_data
            return unless valid?
            Struct.new(
              :id,
              :type,
              :value
            ).new(
              equal_node.attributes['respident']&.value,
              'exactResponse',
              equal_node.content
            )
          end

          private

          def valid?
            return false unless equal_node

            plain_equal_only? || (node_complete? && content_consistent?)
          end

          # A plain varequal on its own is an exact answer with a margin of 0. Anything
          # else that bounds or qualifies it is left unmatched rather than guessed.
          def plain_equal_only?
            @scoring_node.equal_only? && (equal_node.attributes.keys - PLAIN_EQUAL_ATTRIBUTES).empty?
          end

          def node_complete?
            (gte_node && lte_node).present?
          end

          def content_consistent?
            equal_node.content == gte_node.content &&
              equal_node.content == lte_node.content
          end
        end
      end
    end
  end
end
