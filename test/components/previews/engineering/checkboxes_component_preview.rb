module Engineering
  # Not used in the product. These state combinations are kept for testing
  # how the checkbox renders when error, warning, and item states overlap.
  class CheckboxesComponentPreview < FormComponentPreview
    def mixed_states_with_error_and_warning
      custom_model = TestModel.new
      custom_model.valid?
      render(CheckboxesComponent.new(form: form(model: custom_model), method: :favorite_fruits, collection: self.class.fruit_options, item_value_method: :value, item_label_method: :label, warning_message: "Message goes here.", item_states: {"orange" => :indeterminate, "apple" => :disabled}, scope: "mixed_states_with_error_and_warning", legend: "What are your favorite fruits?"))
    end

    def small_mixed_states_with_error_and_warning
      custom_model = TestModel.new
      custom_model.valid?
      render(CheckboxesComponent.new(form: form(model: custom_model), method: :favorite_fruits, collection: self.class.fruit_options, item_value_method: :value, item_label_method: :label, small: true, warning_message: "Message goes here.", item_states: {"orange" => :indeterminate, "apple" => :disabled}, scope: "small_mixed_states_with_error_and_warning", legend: "What are your favorite fruits?"))
    end
  end
end
