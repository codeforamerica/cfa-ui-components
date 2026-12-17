# frozen_string_literal: true

class CheckboxesComponent < AttributeBoundFormElementComponent
  ALLOWED_ITEM_STATES = [:disabled, :indeterminate].freeze

  # scope namespaces both the Alpine store key and the input id/label-for,
  # so multiple instances of this component can coexist on a single page.
  def initialize(form:, method:, collection:, item_value_method:, item_label_method:, legend: nil, aria_labelledby: nil, small: false, warning_message: nil, item_states: {}, scope: nil, css_class: nil)
    raise ArgumentError, "must provide legend: or aria_labelledby:" if legend.nil? && aria_labelledby.nil?
    super(form:, method:, css_class:)
    @collection = collection
    @item_value_method = item_value_method
    @item_label_method = item_label_method
    @small = small
    @warning_message = warning_message
    @item_states = item_states.transform_keys(&:to_s).transform_values(&:to_sym)
    invalid = @item_states.values - ALLOWED_ITEM_STATES
    raise ArgumentError, "Unknown item_states: #{invalid.inspect}. Allowed: #{ALLOWED_ITEM_STATES.inspect}" if invalid.any?
    @scope = scope
    @legend = legend
    @aria_labelledby = aria_labelledby
  end

  private

  def has_error?
    @form.object.errors[@method].any?
  end

  def has_warning?
    @warning_message.present?
  end

  def box_classes
    @small ? "h-4 w-4 rounded-[1px]" : "h-6 w-6 rounded"
  end

  def icon_size
    @small ? 16 : 24
  end

  def border_class
    return "cfa-checkbox--error" if has_error?
    "cfa-checkbox--warning" if has_warning?
  end

  def state_for(value)
    @item_states[value.to_s]
  end

  def store_key
    suffix = @scope.present? ? "_#{@scope}" : ""
    "#{@method}#{suffix}"
  end
end
