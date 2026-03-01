defmodule Hello.StorageTest do
  use ExUnit.Case

  test "upload creates file in uploads directory" do
    # Create a test file
    file_data = "This is a test voice recording"
    filename = "test_voice_#{System.unique_integer()}.wav"
    
    # Upload the file
    result = Hello.Storage.upload(file_data, filename)
    
    # Verify the result is a URL
    assert result == "/uploads/#{filename}"
    
    # Verify the file was created
    uploads_dir = Path.join([__DIR__, "..", "..", "priv", "uploads"])
    file_path = Path.join(uploads_dir, filename)
    
    assert File.exists?(file_path)
    
    # Verify the content
    content = File.read!(file_path)
    assert content == file_data
    
    # Clean up
    File.rm!(file_path)
  end
  
  test "delete removes file" do
    # Create a test file
    file_data = "test content"
    filename = "test_delete_#{System.unique_integer()}.txt"
    upload_url = Hello.Storage.upload(file_data, filename)
    
    # Verify file exists
    uploads_dir = Path.join([__DIR__, "..", "..", "priv", "uploads"])
    file_path = Path.join(uploads_dir, filename)
    assert File.exists?(file_path)
    
    # Delete the file
    result = Hello.Storage.delete(upload_url)
    assert result == :ok
    
    # Verify file is gone
    refute File.exists?(file_path)
  end
end
