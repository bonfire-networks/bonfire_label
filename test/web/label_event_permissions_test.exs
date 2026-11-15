defmodule Bonfire.Label.LabelEventPermissionsTest do
  @moduledoc """
  The label event names the object by id, so it can be sent for any object the sender can read. Only someone with the `:label` permission on the object can label it.
  """
  use Bonfire.Label.ConnCase, async: false
  @moduletag :ui

  import Ecto.Query

  alias Bonfire.Posts

  defp labelled?(label, object_id) do
    Bonfire.Common.Repo.exists?(
      from(e in Bonfire.Data.Edges.Edge,
        where: e.subject_id == ^label.id and e.object_id == ^object_id
      )
    )
  end

  defp publish!(user, text) do
    {:ok, post} =
      Posts.publish(
        current_user: user,
        post_attrs: %{post_content: %{html_body: text}},
        boundary: "public"
      )

    post
  end

  test "someone without the label permission can't label a post" do
    Process.put(:federating, false)

    owner_account = fake_account!()
    owner = fake_user!(owner_account)
    stranger_account = fake_account!()
    stranger = fake_user!(stranger_account)

    {:ok, label} =
      Bonfire.Label.Labels.create(
        Needle.ULID.generate(),
        "Sensitive",
        nil,
        "sensitive#{System.unique_integer([:positive])}"
      )

    post = publish!(owner, "A post to label")
    own_post = publish!(stranger, "Another post, the stranger's own")

    assert Bonfire.Boundaries.can?(owner, :label, post)
    refute Bonfire.Boundaries.can?(stranger, :label, post)

    {:ok, view, _html} = live(conn(user: stranger, account: stranger_account), "/feed/local")

    # control: the event labels a post its sender may label
    render_hook(view, "Bonfire.Label:add", %{
      "id" => own_post.id,
      "label" => label.id,
      "html_body" => "A note on the label"
    })

    assert labelled?(label, own_post.id)

    render_hook(view, "Bonfire.Label:add", %{
      "id" => post.id,
      "label" => label.id,
      "html_body" => "A note on the label"
    })

    refute labelled?(label, post.id),
           "someone without the :label permission labelled another user's post"
  end

  test "someone granted :label but not :tag can label a post" do
    Process.put(:federating, false)

    owner = fake_user!(fake_account!())
    labeller_account = fake_account!()
    labeller = fake_user!(labeller_account)

    {:ok, label} =
      Bonfire.Label.Labels.create(
        Needle.ULID.generate(),
        "Sensitive",
        nil,
        "sensitive#{System.unique_integer([:positive])}"
      )

    post = publish!(owner, "A post to label with only :label")

    {:ok, acl} =
      Bonfire.Boundaries.Acls.get_or_create_object_custom_acl(post, current_user: owner)

    assert [_ | _] =
             Bonfire.Boundaries.Grants.grant(labeller.id, acl.id, [:see, :read, :label], true,
               current_user: owner
             )

    assert Bonfire.Boundaries.can?(labeller, :label, post)
    refute Bonfire.Boundaries.can?(labeller, :tag, post)

    {:ok, view, _html} = live(conn(user: labeller, account: labeller_account), "/feed/local")

    render_hook(view, "Bonfire.Label:add", %{
      "id" => post.id,
      "label" => label.id,
      "html_body" => "A note on the label"
    })

    assert labelled?(label, post.id)
  end
end
