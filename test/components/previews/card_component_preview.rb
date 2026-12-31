class CardComponentPreview < FormComponentPreview
  def default
    render(CardComponent.new) do
      content_tag(:p, content_tag(:strong, "Sample form card")) +
        content_tag(:p, "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Ut volutpat ornare elit a vestibulum. Etiam eget sodales ipsum. Etiam accumsan neque erat.")
    end
  end

  def with_heading
    render(CardComponent.new) do
      content_tag(:h2, "Sample form card") +
        content_tag(:p, "Lorem ipsum dolor sit amet, consectetur adipiscing elit.") +
        content_tag(:p, "Ut volutpat ornare elit a vestibulum.")
    end
  end

  def with_progress_and_radio
  end

  def card_with_radio_fieldset
  end

  def card_with_memorable_date
  end

  def card_with_conditional
  end

  def basic_info_form
  end

  def with_card_level_error
    render(CardComponent.new) do
      content_tag(:h2, "Dependents") +
        content_tag(:p, "No dependents added yet.") +
        content_tag(:p, "Add at least one dependent.", class: "form_errors type-body-label")
    end
  end

  def with_interspersed_headings
    render(CardComponent.new) do
      content_tag(:h2, "Name") +
        content_tag(:p, "Text field 1") +
        content_tag(:p, "Text field 2") +
        content_tag(:h2, "Date of birth") +
        content_tag(:p, "Date picker") +
        content_tag(:h2, "Social security") +
        content_tag(:p, "TIN field")
    end
  end

  def informational
    render(CardComponent.new(variant: :informational)) do
      content_tag(:h2, "Informational card") +
        content_tag(:ul) do
          safe_join([
            content_tag(:li, "Lorem ipsum dolor sit amet"),
            content_tag(:li, "Consectetur adipiscing elit"),
            content_tag(:li, "Ut volutpat ornare elit a vestibulum")
          ])
        end
    end
  end

  def action
    render(CardComponent.new) do |card|
      card.with_button { content_tag(:button, "Button", class: "btn btn--primary btn--large") }
      safe_join([
        content_tag(:h2, "This is the card title"),
        content_tag(:p, "This is the card content")
      ])
    end
  end
end
