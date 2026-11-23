defmodule Bonfire.Label.Web.Routes do
  @behaviour Bonfire.UI.Common.RoutesModule

  defmacro __using__(_) do
    quote do
      # pages anyone can view
      scope "/bonfire_label/", Bonfire.Label.Web do
        pipe_through(:browser)

        live("/", HomeLive)
        live("/about", AboutLive)
      end

      # pages only guests can view
      scope "/bonfire_label/", Bonfire.Label.Web do
        pipe_through(:browser)
        pipe_through(:guest_only)
      end

      # pages you need an account to view
      scope "/bonfire_label/", Bonfire.Label.Web do
        pipe_through(:browser)
        pipe_through(:account_required)
      end

      # pages you need to view as a user
      scope "/", Bonfire.Label.Web do
        pipe_through(:browser)
        pipe_through(:user_required)

        live("/labels", LabelsLive)
        live("/labels/:id", LabelsLive)
        live("/labels/:id/settings", LabelSettingsLive)
      end

      # pages only admins can view
      scope "/bonfire_label/admin", Bonfire.Label.Web do
        pipe_through(:browser)
        pipe_through(:admin_required)
      end
    end
  end
end
