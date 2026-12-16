# frozen_string_literal: true

require "application_system_test_case"

class SelectChangeEventTest < JavaScriptSystemTestCase
  test "choosing a select option fires a bubbling change event from the hidden input" do
    visit "/rails/view_components/select_component/default"
    record_change_events

    choose_option "Banana"

    assert_equal [{"tag" => "INPUT", "value" => "banana"}], recorded_change_events
  end

  test "choosing a memorable date month fires a change event" do
    visit "/rails/view_components/memorable_date_component/default"
    record_change_events

    choose_option "March"

    assert_equal [{"tag" => "INPUT", "value" => "3"}], recorded_change_events
  end

  test "choosing the already-selected option fires no change event" do
    visit "/rails/view_components/select_component/default"
    choose_option "Banana"
    record_change_events

    choose_option "Banana"

    assert_equal [], recorded_change_events
  end

  private

  def record_change_events
    execute_script(<<~JS)
      window.changeEvents = [];
      document.addEventListener("change", (event) => {
        window.changeEvents.push({ tag: event.target.tagName, value: event.target.value });
      });
    JS
  end

  def recorded_change_events
    evaluate_script("window.changeEvents")
  end

  def choose_option(label)
    find("[role='combobox']").click
    find("[role='option']", text: label).click
  end
end
