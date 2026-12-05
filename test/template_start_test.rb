# frozen_string_literal: true

require "test_helper"

class TemplateStartTest < Minitest::Test
  def test_makes_the_template_for_a_text_that_starts_with_the_answer_and_the_subject_it_holds
    start = Alibi::TemplateStart.new(answer: "Tried A.", subject: "lib/a.rb:2: x # TODO")
    template = start.template("Why?")

    assert_kind_of(Alibi::Template, template)
    assert_equal(Alibi::Template.new("Why?", answer: "Tried A.", subject: "lib/a.rb:2: x # TODO").to_s, template.to_s)
  end

  def test_starts_from_no_answer_and_shows_no_subject_when_it_holds_none
    assert_equal(Alibi::Template.new("Why?").to_s, Alibi::TemplateStart.new.template("Why?").to_s)
  end
end
