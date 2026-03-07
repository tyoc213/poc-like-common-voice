defmodule HelloWeb.PageHTML do
  @moduledoc """
  This module contains pages rendered by PageController.

  See the `page_html` directory for all templates available.
  """
  use HelloWeb, :html

  embed_templates "page_html/*"

  defp get_flash(flash, key) do
    case flash do
      %{^key => value} -> value
      _ -> nil
    end
  end
end
