defmodule Bonfire.Label.RuntimeConfig do
  use Bonfire.Common.Localise
  import Bonfire.UI.Common.Modularity.DeclareHelpers

  # declare_settings(:toggle, l("Labels in the composer"),
  #   keys: [Bonfire.Label.Web.NewLabelLive, :in_composer],
  #   default_value: false,
  #   description: l("Let signed-in users create labels from the composer."),
  #   scope: :instance
  # )

  @behaviour Bonfire.Common.ConfigModule
  def config_module, do: true

  @doc """
  NOTE: you can override this default config in your app's `runtime.exs`, by placing similarly-named config keys below the `Bonfire.Common.Config.LoadExtensionsConfig.load_configs()` line
  """
  def config do
    # config :bonfire_label,
    #   modularity: :disabled
  end
end
