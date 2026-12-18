# frozen_string_literal: true

require "application_system_test_case"

class ComponentClearTest < JavaScriptSystemTestCase
  test "clearing a memorable date empties every part and fires no change event" do
    visit "/rails/view_components/memorable_date_component/with_pre_filled_values"
    record_change_events

    execute_script("Alpine.$data(document.querySelector('.memorable-date')).clear()")

    assert_selector "button[role='combobox']", text: I18n.t("cfaui.memorable_date.month_select")
    assert_equal ["", "", ""], memorable_date_values
    assert_equal [], recorded_change_events
  end

  test "setting a memorable date fills every part and fires no change event" do
    visit "/rails/view_components/memorable_date_component/default"
    record_change_events

    execute_script("Alpine.$data(document.querySelector('.memorable-date')).setValue({ year: '1990', month: 3, day: '14' })")

    assert_selector "button[role='combobox']", text: "March"
    assert_equal ["3", "14", "1990"], memorable_date_values
    assert_equal [], recorded_change_events
  end

  test "setValue selects the matching option and fires no change event" do
    visit "/rails/view_components/select_component/default"
    record_change_events

    select_data("setValue('banana')")

    assert_selector "button[role='combobox']", text: "Banana"
    assert_equal "banana", hidden_value
    assert_equal [], recorded_change_events
  end

  test "setValue with an unknown value keeps the current selection" do
    visit "/rails/view_components/select_component/default"
    choose_option "Banana"

    select_data("setValue('bogus')")

    assert_selector "button[role='combobox']", text: "Banana"
    assert_equal "banana", hidden_value
  end

  test "clearing a select shows the placeholder, deselects every option, and fires no change event" do
    visit "/rails/view_components/select_component/default"
    choose_option "Banana"
    record_change_events

    select_data("clear()")

    assert_selector "button[role='combobox']", text: I18n.t("cfaui.select.placeholder")
    assert_equal "", hidden_value
    assert_no_selector "[role='option'][aria-selected='true']", visible: false
    assert_equal [], recorded_change_events
  end

  test "clearing a select restores its configured placeholder, not the default" do
    visit "/rails/view_components/select_component/default"
    select_data("placeholder = 'Pick a fruit'")
    choose_option "Banana"

    select_data("clear()")

    assert_selector "button[role='combobox']", text: "Pick a fruit"
    assert_no_selector "button[role='combobox']", text: I18n.t("cfaui.select.placeholder")
  end

  test "opening a cleared select points aria-activedescendant at no option" do
    visit "/rails/view_components/select_component/default"
    choose_option "Banana"
    select_data("clear()")

    find("[role='combobox']").click

    assert_nil find("[role='combobox']")["aria-activedescendant"]
  end

  test "clearing an optional select selects its placeholder option" do
    visit "/rails/view_components/select_component/optional"
    choose_option "Banana"

    select_data("clear()")

    assert_equal "", hidden_value
    assert_selector "[role='option'][aria-selected='true']", text: I18n.t("cfaui.select.placeholder"), visible: false
  end

  private

  def select_data(call)
    execute_script("Alpine.$data(document.querySelector('.cfa-custom-select')).#{call}")
  end

  def hidden_value
    find(".cfa-custom-select input[type='hidden']", visible: false).value
  end

  def memorable_date_values
    evaluate_script(<<~JS)
      Array.from(document.querySelectorAll(".memorable-date input")).map((input) => input.value)
    JS
  end
end
