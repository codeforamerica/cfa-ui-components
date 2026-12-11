# frozen_string_literal: true

require "application_system_test_case"

class ModalFocusTrapTest < JavaScriptSystemTestCase
  test "Tab still moves focus after the modal closes right after opening" do
    visit "/rails/view_components/modal_component/default"

    page.execute_script(<<~JS)
      window.dispatchEvent(new CustomEvent("first-modal"))
      setTimeout(() => window.dispatchEvent(new CustomEvent("first-modal")), 5)
    JS
    assert_no_selector "[role='dialog']", visible: true
    assert_no_selector :xpath, "//*[@aria-hidden='true'][.//button[normalize-space()='Open Modal']]"

    open_button = find_button("Open Modal")
    open_button.execute_script("this.focus()")
    page.driver.browser.keyboard.type(:Tab)

    assert_no_selector "button:focus", text: "Open Modal"
  end
end
