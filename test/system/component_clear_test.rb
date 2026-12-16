# frozen_string_literal: true

require "application_system_test_case"

class ComponentClearTest < JavaScriptSystemTestCase
  test "clearing a memorable date empties every part and fires no change event" do
    visit "/rails/view_components/memorable_date_component/with_pre_filled_values"
    record_change_events

    execute_script("Alpine.$data(document.querySelector('.memorable-date')).clear()")

    assert_selector "button[role='combobox']", text: I18n.t("cfaui.memorable_date.month_select")
    assert_equal ["", "", ""], evaluate_script(<<~JS)
      Array.from(document.querySelectorAll(".memorable-date input")).map((input) => input.value)
    JS
    assert_equal [], recorded_change_events
  end

  test "setValue selects the matching option" do
    visit "/rails/view_components/select_component/default"

    execute_script("Alpine.$data(document.querySelector('.cfa-custom-select')).setValue('banana')")

    assert_selector "button[role='combobox']", text: "Banana"
    assert_equal "banana", find("input[type='hidden']", visible: false).value
  end

  test "clearing a select shows the placeholder" do
    visit "/rails/view_components/select_component/default"
    choose_option "Banana"

    execute_script("Alpine.$data(document.querySelector('.cfa-custom-select')).clear()")

    assert_selector "button[role='combobox']", text: I18n.t("cfaui.select.placeholder")
    assert_equal "", find("input[type='hidden']", visible: false).value
  end

  private

  def record_change_events
    execute_script(<<~JS)
      window.changeEvents = [];
      document.addEventListener("change", (event) => { window.changeEvents.push(event.target.value); });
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
