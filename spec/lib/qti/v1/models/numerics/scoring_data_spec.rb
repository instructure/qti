describe Qti::V1::Models::Numerics::ScoringData do
  def scoring_data(conditionvar)
    xml = <<~XML
      <respcondition xmlns="http://www.imsglobal.org/xsd/ims_qtiasiv1p2" continue="No">
        <conditionvar>#{conditionvar}</conditionvar>
        <setvar action="Set" varname="SCORE">100</setvar>
      </respcondition>
    XML
    described_class.new(Nokogiri::XML(xml).root).scoring_data
  end

  def self.bounded(equal, lower, upper, lower_var: 'vargte', equal_attributes: '')
    '<or>' \
      "<varequal respident=\"response1\"#{equal_attributes}>#{equal}</varequal>" \
      "<and><#{lower_var} respident=\"response1\">#{lower}</#{lower_var}>" \
      "<varlte respident=\"response1\">#{upper}</varlte></and>" \
      '</or>'
  end

  {
    'a plain varequal' => ['<varequal respident="response1">42</varequal>', 'exactResponse'],
    'a plain varequal inside an or' => ['<or><varequal respident="response1">42</varequal></or>', 'exactResponse'],
    'a plain varequal with a case attribute' => ['<varequal respident="response1" case="No">42</varequal>',
                                                 'exactResponse'],
    'an exact answer with its bounds' => [bounded('42.0', '42.0', '42.0'), 'exactResponse'],
    'a margin of error' => [bounded('42.0', '37.0', '47.0'), 'marginOfError'],
    'a margin attribute with its bounds' => [
      bounded('200.0', '160.0', '240.0', equal_attributes: ' margintype="percent" margin="20.0"'), 'marginOfError'
    ],
    'a precision' => [bounded('42.0', '41.95', '42.05', lower_var: 'vargt'), 'preciseResponse'],
    'a range' => ['<and><vargte respident="response1">1</vargte><varlte respident="response1">5</varlte></and>',
                  'withinARange']
  }.each do |shape, (conditionvar, type)|
    it "reads #{shape} as #{type}" do
      expect(scoring_data(conditionvar).type).to eq(type)
    end
  end

  # Reading any of these as an exact answer would silently drop what bounds or qualifies it
  {
    'a varequal with a margin attribute' => '<varequal respident="response1" margin="5">42</varequal>',
    'a varequal with a precision attribute' => '<varequal respident="response1" precision="3">42</varequal>',
    'a varequal next to a vargt only' =>
      '<varequal respident="response1">42</varequal><vargt respident="response1">41</vargt>',
    'a varequal next to a varlt only' =>
      '<varequal respident="response1">42</varequal><varlt respident="response1">43</varlt>',
    'a varequal next to a vargte only' =>
      '<varequal respident="response1">42</varequal><vargte respident="response1">41</vargte>',
    'a varequal next to a varlte only' =>
      '<varequal respident="response1">42</varequal><varlte respident="response1">43</varlte>',
    'a varequal inside a not' => '<not><varequal respident="response1">42</varequal></not>',
    'two varequals in an or' =>
      '<or><varequal respident="response1">4</varequal><varequal respident="response1">5</varequal></or>'
  }.each do |shape, conditionvar|
    it "rejects #{shape}" do
      expect { scoring_data(conditionvar) }.to raise_error(described_class::UnsupportedNumreicType)
    end
  end
end
