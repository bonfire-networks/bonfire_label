defmodule Bonfire.Label.Web.LabelSettingsLive do
  @moduledoc "A label's settings: its colour and icon (`Bonfire.Classify.Web.AppearanceLive`), for someone who may configure it."
  use Bonfire.UI.Common.Web, :surface_live_view

  on_mount {LivePlugs, [Bonfire.UI.Me.LivePlugs.LoadCurrentUser]}

  def mount(%{"id" => id}, _session, socket) do
    case Bonfire.Classify.Categories.get(id, [:default, current_user: current_user(socket)]) do
      {:ok, %{type: :label} = label} ->
        {:ok,
         assign(socket,
           page: "labels",
           page_title: l("Label settings"),
           back: true,
           without_secondary_widgets: true,
           category: label,
           name: e(label, :profile, :name, nil) || e(label, :character, :username, nil)
         )}

      _ ->
        raise Bonfire.Fail, :not_found
    end
  end
end
