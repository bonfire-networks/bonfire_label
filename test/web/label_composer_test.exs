defmodule Bonfire.Label.LabelComposerTest do
  @moduledoc "The composer offers Label as a type only once the instance switches it on."
  use Bonfire.Label.ConnCase, async: false
  @moduletag :ui

  alias Bonfire.Label.Web.NewLabelLive
  alias Bonfire.UI.Common.SmartInput.LiveHandler

  @key [:bonfire_label, NewLabelLive, :in_composer]

  setup do
    on_exit(fn -> Process.delete(@key) end)
  end

  test "Label is not a composer type until the instance switches it on" do
    Process.delete(@key)
    refute NewLabelLive.smart_input_tray?()
    refute NewLabelLive in LiveHandler.tray_types(nil)

    Process.put(@key, true)
    assert NewLabelLive.smart_input_tray?()
    assert NewLabelLive in LiveHandler.tray_types(nil)
  end
end
