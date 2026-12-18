// @ts-nocheck
import type { Alpine } from "alpinejs";

type Option = { value: string; label: string };

type CfaSelectOpts = {
  options: Option[];
  value?: string;
  label?: string;
  activeIndex?: number;
  placeholder?: string;
  disabled?: boolean;
  buttonId: string;
  listboxId: string;
};

export default function (Alpine: Alpine) {
  Alpine.data("cfaSelect", (opts: CfaSelectOpts) => ({
    open: false,
    disabled: !!opts.disabled,
    value: opts.value ?? "",
    label: opts.label ?? "",
    options: opts.options ?? [],
    activeIndex: opts.activeIndex ?? -1,
    placeholder: opts.placeholder ?? "",
    keyboardActive: false,
    typeahead: "",
    typeaheadTimer: null as ReturnType<typeof setTimeout> | null,
    buttonId: opts.buttonId,
    listboxId: opts.listboxId,

    optionId(i: number) {
      return `${this.buttonId}-option-${i}`;
    },

    openList() {
      if (this.disabled) return;
      this.open = true;
      // Safari/Firefox on macOS do not focus a <button> on click, so keydown
      // (and thus typeahead) would otherwise never reach this combobox. Focus it
      // explicitly whenever the list opens.
      this.$refs.button?.focus();
    },
    closeList() {
      this.open = false;
      this.keyboardActive = false;
    },
    toggleList() {
      this.open ? this.closeList() : this.openList();
    },

    moveActive(delta: number) {
      if (!this.options.length) return;
      const start = this.activeIndex < 0 ? (delta > 0 ? -1 : 0) : this.activeIndex;
      this.activeIndex = (start + delta + this.options.length) % this.options.length;
      this.keyboardActive = true;
    },

    selectAt(i: number) {
      if (this.disabled) return;
      const opt = this.options[i];
      if (!opt) return;
      const changed = this.value !== String(opt.value);
      this.value = String(opt.value);
      this.label = opt.label;
      this.activeIndex = i;
      this.closeList();
      this.$refs.button?.focus();
      // Fire `change` like a native <select>, once x-model has synced the hidden input.
      if (changed) {
        this.$nextTick(() => {
          this.$root.querySelector("input[type=hidden]")?.dispatchEvent(new Event("change", { bubbles: true }));
        });
      }
    },

    // Programmatic reset for callers outside the component; fires no `change`.
    // An unknown value is ignored (unlike a native <select>, which blanks) so a
    // typo can't silently wipe the user's choice.
    setValue(value: string) {
      const index = this.options.findIndex((option) => option.value === String(value));
      if (index === -1 && String(value) !== "") {
        console.warn(`cfaSelect: no option with value ${JSON.stringify(value)}`);
        return;
      }
      const option = this.options[index];
      this.value = option ? option.value : "";
      this.label = option ? option.label : this.placeholder;
      this.activeIndex = index;
    },
    clear() {
      this.setValue("");
    },

    onTypeahead(char: string) {
      if (this.typeaheadTimer) clearTimeout(this.typeaheadTimer);
      this.typeaheadTimer = setTimeout(() => {
        this.typeahead = "";
      }, 500);
      this.typeahead += char.toLowerCase();
      const buf = this.typeahead;
      const allSame = buf.length > 1 && buf.split("").every((c) => c === buf[0]);
      const search = allSame ? buf[0] : buf;
      const start = allSame ? (this.activeIndex + 1) % this.options.length : 0;
      for (let i = 0; i < this.options.length; i++) {
        const idx = (start + i) % this.options.length;
        if (this.options[idx].label.toLowerCase().startsWith(search)) {
          this.activeIndex = idx;
          this.keyboardActive = true;
          if (!this.open) this.openList();
          return;
        }
      }
    },

    onButtonKeydown(e: KeyboardEvent) {
      if (this.disabled) return;
      switch (e.key) {
        case "ArrowDown":
        case "ArrowUp": {
          e.preventDefault();
          this.moveActive(e.key === "ArrowDown" ? 1 : -1);
          if (this.open) break;
          const opt = this.options[this.activeIndex];
          if (opt) {
            this.value = String(opt.value);
            this.label = opt.label;
          }
          break;
        }
        case "Enter":
        case " ":
          e.preventDefault();
          this.open && this.activeIndex >= 0 ? this.selectAt(this.activeIndex) : this.openList();
          break;
        case "Escape":
          if (this.open) {
            e.preventDefault();
            this.closeList();
          }
          break;
        case "Home":
          if (this.open) {
            e.preventDefault();
            this.activeIndex = 0;
          }
          break;
        case "End":
          if (this.open) {
            e.preventDefault();
            this.activeIndex = this.options.length - 1;
          }
          break;
        case "Tab":
          if (this.open) {
            if (this.activeIndex >= 0) {
              const opt = this.options[this.activeIndex];
              this.value = String(opt.value);
              this.label = opt.label;
            }
            this.closeList();
          }
          break;
        default:
          if (e.key.length === 1 && !e.ctrlKey && !e.metaKey && !e.altKey) {
            e.preventDefault();
            this.onTypeahead(e.key);
          }
      }
    },
  }));
}
