defmodule Bonfire.Label.LabelAppearanceTest do
  @moduledoc "A label's settings page: its colour and icon, for someone who may configure it."
  use Bonfire.Label.ConnCase, async: false
  @moduletag :ui

  import PhoenixTest
  use Bonfire.Common.Utils
  alias Bonfire.Classify.Appearance
  alias Bonfire.Classify.Categories

  setup do
    account = fake_account!()
    owner = fake_user!(account)

    {:ok, label} =
      Categories.create(owner, %{
        name: "Family friendly",
        username: "family_friendly_#{System.unique_integer([:positive])}",
        type: :label
      })

    {:ok, owner: owner, account: account, label: label, conn: conn(user: owner, account: account)}
  end

  defp reload(label) do
    {:ok, label} = Categories.get(id(label), [:default, skip_boundary_check: true])
    Appearance.preload(label)
  end

  test "its creator picks a colour and an icon, and resets them", %{conn: conn, label: label} do
    session =
      conn
      |> visit("/labels/#{label.id}/settings")
      |> assert_has("[data-role=page_title]", text: "Label settings")
      |> assert_has("[data-role=appearance_picker]")
      |> click_button("[data-swatch=amber]", "amber")
      |> assert_has("[data-swatch=amber][aria-pressed=true]")
      |> click_button("[data-icon='ph:baby-fill']", "baby")
      |> assert_has("[data-icon='ph:baby-fill'][aria-pressed=true]")

    assert Appearance.own_colour(reload(label)) == "amber"
    assert Appearance.icon(reload(label)) == "ph:baby-fill"

    session
    |> click_button("[data-role=reset_colour]", "Reset")
    |> click_button("[data-role=reset_icon]", "Reset")

    assert Appearance.own_colour(reload(label)) == nil
    assert Appearance.icon(reload(label)) == nil
  end

  test "someone who may not configure the label sees no picker", %{label: label} do
    account = fake_account!()
    stranger = fake_user!(account)

    conn(user: stranger, account: account)
    |> visit("/labels/#{label.id}/settings")
    |> assert_has("[data-role=page_title]", text: "Label settings")
    |> refute_has("[data-role=appearance_picker]")
    |> assert_has("main", text: "cannot")

    assert Appearance.own_colour(reload(label)) == nil
  end

  test "the label's page has a band in its colour only when one is set", %{
    conn: conn,
    owner: owner,
    label: label
  } do
    conn
    |> visit("/labels/#{label.id}")
    |> refute_has("[data-role=label_hero_band]")

    {:ok, _} = Appearance.set_colour(label, "amber", current_user: owner)

    conn
    |> visit("/labels/#{label.id}")
    |> assert_has("[data-role=label_hero_band].topic-amber")
  end
end
