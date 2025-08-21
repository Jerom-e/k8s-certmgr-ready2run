resource "null_resource" "install-cert-mgr" {
 
   provisioner "local-exec" {
    command = <<EOT
      chmod +x ./sh/script01-deploy-crt-mgr.sh
      ./sh/script01-deploy-crt-mgr.sh
    EOT
  
  }

}
