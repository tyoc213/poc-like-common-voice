defmodule AppBusinessContext do
  @moduledoc """
  AppBusinessContext keeps the contexts that define your domain
  and business logic.

  Contexts are also responsible for managing your data, regardless
  if it comes from the database, an external API or others.
  """

  alias Hello.Repo
  import Ecto.Query, warn: false

  def repo, do: Repo

  ## Text operations

  @doc """
  Creates a new text.
  
  If user_id is provided, the text will be created in the user's preferred language
  if no language is specified.
  """
  def create_text(attrs) do
    # If no language specified and user_id exists, use user's preferred language
    attrs_with_language = 
      case {attrs[:language], attrs[:user_id]} do
        {nil, user_id} when is_integer(user_id) ->
          user = Repo.get(Hello.Accounts.User, user_id)
          if user do
            preferred_lang = Hello.Accounts.get_user_preferred_language(user)
            if preferred_lang do
              Map.put(attrs, :language, preferred_lang)
            else
              attrs
            end
          else
            attrs
          end
        {_lang, _user} -> attrs
      end
    
    %Hello.Text{}
    |> Hello.Text.changeset(attrs_with_language)
    |> Repo.insert()
  end

  @doc """
  Returns all texts in a specific language.
  """
  def list_texts_by_language(language) when is_binary(language) do
    from(t in Hello.Text, where: t.language == ^language, order_by: [desc: t.inserted_at])
    |> Repo.all()
  end

  @doc """
  Returns all pending texts in a specific language.
  """
  def list_pending_texts_by_language(language) when is_binary(language) do
    from(t in Hello.Text, where: t.language == ^language and t.status == "pending", order_by: [desc: t.inserted_at])
    |> Repo.all()
  end

  @doc """
  Gets a single text by ID.
  """
  def get_text!(id), do: Repo.get!(Hello.Text, id)

  ## Voice operations

  @doc """
  Creates a new voice recording.
  
  The voice is linked to a text, which already has a language.
  """
  def create_voice(attrs) do
    %Hello.Voice{}
    |> Hello.Voice.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Returns all voices for a specific text.
  """
  def list_voices_by_text(text_id) when is_integer(text_id) do
    from(v in Hello.Voice, where: v.text_id == ^text_id, order_by: [desc: v.inserted_at])
    |> Repo.all()
  end

  ## Vote operations

  @doc """
  Creates a new vote.
  """
  def create_vote(attrs) do
    %Hello.Voice{}
    |> Hello.Voice.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Counts up votes for a text.
  """
  def count_up_votes_for_text(text_id) when is_integer(text_id) do
    from(v in Hello.Vote, 
         where: v.target_id == ^text_id and v.target_type == "text" and v.vote_type == "up",
         select: count(v.id))
    |> Repo.one()
    |> case do
      nil -> 0
      count -> count
    end
  end

  @doc """
  Counts down votes for a text.
  """
  def count_down_votes_for_text(text_id) when is_integer(text_id) do
    from(v in Hello.Vote, 
         where: v.target_id == ^text_id and v.target_type == "text" and v.vote_type == "down",
         select: count(v.id))
    |> Repo.one()
    |> case do
      nil -> 0
      count -> count
    end
  end

  @doc """
  Counts up votes for a voice.
  """
  def count_up_votes_for_voice(voice_id) when is_integer(voice_id) do
    from(v in Hello.Vote, 
         where: v.target_id == ^voice_id and v.target_type == "voice" and v.vote_type == "up",
         select: count(v.id))
    |> Repo.one()
    |> case do
      nil -> 0
      count -> count
    end
  end

  @doc """
  Counts down votes for a voice.
  """
  def count_down_votes_for_voice(voice_id) when is_integer(voice_id) do
    from(v in Hello.Vote, 
         where: v.target_id == ^voice_id and v.target_type == "voice" and v.vote_type == "down",
         select: count(v.id))
    |> Repo.one()
    |> case do
      nil -> 0
      count -> count
    end
  end
end
