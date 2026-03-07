defmodule Hello.Storage do
  @moduledoc "Storage module for handling file uploads using local filesystem."
  
  def upload(file_data, filename) do
    uploads_dir = get_uploads_dir()
    File.mkdir_p!(uploads_dir)
    
    # Handle both file content and Plug.Upload structs
    file_content = 
      if is_binary(file_data) do
        file_data
      else
        # Assume it's a Plug.Upload struct with a :path field
        file_path = file_data.path
        File.read!(file_path)
      end
    
    file_path = Path.join(uploads_dir, filename)
    File.write!(file_path, file_content)
    
    "/uploads/#{filename}"
  end
  
  def delete(url) do
    filename = Path.basename(url)
    uploads_dir = get_uploads_dir()
    file_path = Path.join(uploads_dir, filename)
    
    if File.exists?(file_path) do
      File.rm!(file_path)
      :ok
    else
      {:error, :not_found}
    end
  end
  
  defp get_uploads_dir do
    config = Application.get_env(:hello, :local_storage, [])
    
    if config[:uploads_dir] do
      Path.expand(config[:uploads_dir])
    else
      # Use the project root by checking if we're in a Mix project
      case Mix.Project.config() do
        nil ->
          # Not in a Mix project (e.g., running as a release)
          # Use the application's priv directory
          priv_dir = :code.priv_dir(:hello)
          if priv_dir != :error do
            Path.join([priv_dir, "uploads"])
          else
            # Final fallback - use priv/uploads relative to current directory
            Path.expand("priv/uploads")
          end
        _project_config ->
          # In a Mix project, use the project root
          # Use File.cwd!() to get current working directory at runtime
          cwd = File.cwd!()
          
          # Check if we're already in the project root
          if File.exists?(Path.join(cwd, "mix.exs")) do
            Path.join([cwd, "priv", "uploads"])
          else
            # We might be in lib/hello, so go up to find the project root
            # Try going up 2 levels from cwd
            project_root = Path.dirname(Path.dirname(cwd))
            if File.exists?(Path.join(project_root, "mix.exs")) do
              Path.join([project_root, "priv", "uploads"])
            else
              # Fallback to cwd
              Path.join([cwd, "priv", "uploads"])
            end
          end
      end
    end
  end
end
