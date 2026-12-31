# frozen_string_literal: true

require "application_system_test_case"

# Cascade-contract test: asserts the *rendered* spacing that encodes design
# intent, rather than pixel-diffing. Catches cascade / layer-order regressions
# deterministically (e.g. a fieldset margin stacking on top of `.cfa-card`'s
# gap) without being brittle to unrelated changes.
#
# NOTE: this is only trustworthy because the preview layout loads the single
# compiled `application` bundle. The old `stylesheet_link_tag :app` glob
# double-loaded CSS and masked exactly this class of bug.
class CardSpacingTest < JavaScriptSystemTestCase
  # --spacing-cfa-med
  CARD_CHILD_GAP = 16
  # --spacing-cfa-sm
  ERROR_GAP = 8
  # --spacing-cfa-lg padding + 1px border
  CARD_TOP_INSET = 25

  test "a fieldset directly inside a card sits one gap below the heading" do
    visit "/rails/view_components/card_component/card_with_radio_fieldset"

    assert_equal CARD_CHILD_GAP, gap_between(".cfa-card > h2", ".cfa-card > fieldset.fieldset-group"),
      "The fieldset should sit one `.cfa-card` gap below the heading; " \
      "a margin on `.fieldset-group` likely stacked on top of it."
  end

  test "a memorable date directly inside a card sits one gap below the previous field" do
    visit "/rails/view_components/card_component/card_with_memorable_date"

    gap = evaluate_script(<<~JS)
      (() => {
        const date = document.querySelector('.cfa-card > fieldset.memorable-date');
        return Math.round(date.getBoundingClientRect().top - date.previousElementSibling.getBoundingClientRect().bottom);
      })()
    JS
    assert_equal CARD_CHILD_GAP, gap,
      "The memorable date should sit one `.cfa-card` gap below the previous field; " \
      "a margin on `.memorable-date` likely stacked on top of it."
  end

  test "a shown conditional inside a card is spaced like any other child" do
    visit "/rails/view_components/card_component/card_with_conditional"
    assert_text "Why bananas?"

    assert_equal CARD_CHILD_GAP, gap_between(".cfa-card fieldset", "[data-testid='shown-conditional-content']")
    assert_equal CARD_CHILD_GAP, gap_between("[data-testid='shown-conditional-content']", "[data-testid='after-shown-conditional']")
  end

  test "a hidden conditional as a card's first child adds no space" do
    visit "/rails/view_components/card_component/card_with_conditional"
    assert_no_text "Why apples?"

    inset = evaluate_script(<<~JS)
      Math.round(
        document.querySelector("[data-testid='after-hidden-conditional']").getBoundingClientRect().top -
        document.querySelectorAll('.cfa-card')[1].getBoundingClientRect().top
      )
    JS
    assert_equal CARD_TOP_INSET, inset
  end

  test "an error directly inside a card sits close to the item above" do
    visit "/rails/view_components/card_component/with_card_level_error"

    assert_equal ERROR_GAP, gap_between(".cfa-card > p:not(.form_errors)", ".cfa-card > .form_errors"),
      "A card-level error should sit `cfa-sm` below the item above; " \
      "its own margin likely stacked on top of the `.cfa-card` gap."
  end

  private

  def gap_between(above, below)
    evaluate_script(<<~JS)
      Math.round(
        document.querySelector(#{below.to_json}).getBoundingClientRect().top -
        document.querySelector(#{above.to_json}).getBoundingClientRect().bottom
      )
    JS
  end
end
