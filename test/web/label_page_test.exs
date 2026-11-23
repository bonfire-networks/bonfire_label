defmodule Bonfire.Label.LabelPageTest do
  @moduledoc "A label's own page renders for a signed-in user, with its actions menu once."
  use Bonfire.Label.ConnCase, async: false
  @moduletag :ui

  import PhoenixTest
  use Bonfire.Common.Utils
  alias Bonfire.Classify.Categories

  setup do
    account = fake_account!()
    me = fake_user!(account)

    {:ok, label} =
      Categories.create(me, %{
        name: "Family friendly",
        username: "family_friendly_#{System.unique_integer([:positive])}",
        type: :label
      })

    {:ok, label: label, me: me, conn: conn(user: me, account: account)}
  end

  test "visiting a label's page shows its name", %{conn: conn, label: label} do
    conn
    |> visit("/labels/#{label.id}")
    |> assert_has("[data-id=category]", text: "Family friendly")
  end

  test "a label with a picked icon shows it in the page header, one without shows none", %{
    conn: conn,
    label: label,
    me: me
  } do
    header_icon = "[data-role=page_header_icon]"

    conn
    |> visit("/labels/#{label.id}")
    |> assert_has("[data-role=page_title]", text: "Family friendly")
    |> refute_has(header_icon)

    {:ok, _} =
      Bonfire.Classify.Appearance.set_icon(label, "ph:baby-fill", current_user: me)

    conn
    |> visit("/labels/#{label.id}")
    |> assert_has("#{header_icon} [data-role=group_tile][data-icon='ph:baby-fill']")
  end
end
