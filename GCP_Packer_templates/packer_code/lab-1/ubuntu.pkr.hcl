packer {
  required_plugins {
    googlecompute = {
      source  = "github.com/hashicorp/googlecompute"
      version = "~> 1"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "~> 1"
    }
  }
}

source "googlecompute" "ubuntu" {
  project_id              = "gke-shruti"
  zone                    = "us-central1-a"
  machine_type            = "e2-micro"

  image_name              = "packer-ubuntu-gcp-{{timestamp}}"
  image_family            = "packer-ubuntu"

  source_image_family     = "ubuntu-2204-lts"
  source_image_project_id = ["ubuntu-os-cloud"]

  credentials_file = "packer-sa-key.json"

  # THIS USER EXISTS
  ssh_username = "ubuntu"
}

build {
  sources = ["source.googlecompute.ubuntu"]

  provisioner "ansible" {
    playbook_file = "ansible/playbook.yml"
    #user          = "ubuntu"
    use_proxy     = false

    extra_arguments = [
      "--ssh-extra-args=-o IdentitiesOnly=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
    ]
  }

  provisioner "shell" {
    inline = [
      "export DEBIAN_FRONTEND=noninteractive",
      "sudo apt-get update",
      "sudo apt-get install -y python3 python3-pip",
      "pip3 install flask requests"
    ]
  }
}
