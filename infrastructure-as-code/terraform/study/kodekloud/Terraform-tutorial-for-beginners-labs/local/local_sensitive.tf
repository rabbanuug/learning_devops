# content
# content_base64
# directory_permission
# file_permission
# source

resource "local_sensitive_file" "games" {
  filename     = "/root/favorite-games" # required
  content  = "FIFA 21"
}

resource "local_sensitive_file" "foo" {
  content  = "foo!"
  filename = "${path.module}/foo.bar"
}