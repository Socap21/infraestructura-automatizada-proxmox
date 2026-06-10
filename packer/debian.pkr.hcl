variable "proxmox_url" {
  type    = string
  default = "https://<TU_IP_PROXMOX>:8006/api2/json"
}

variable "proxmox_token_id" {
  type    = string
  default = "root@pam!packer-token"
}

variable "proxmox_token_secret" {
  type      = string
  sensitive = true
}

variable "proxmox_node" {
  type    = string
  default = "pve"
}

variable "iso_url" {
  type = string
}

source "proxmox-iso" "debian" {
  proxmox_url              = var.proxmox_url
  username                 = var.proxmox_token_id
  token                    = var.proxmox_token_secret
  node                     = var.proxmox_node
  insecure_skip_tls_verify = true

  vm_id    = 9000
  vm_name  = "debian-template"

  cpu_type    = "qemu64"
  disable_kvm = true
  cores       = 2
  memory      = 2048
  os          = "l26"

  # CRITICO - qemu_agent false para no bloquear conversion a template
  qemu_agent = false

  boot_iso {
    iso_file     = var.iso_url
    iso_checksum = "none"
    unmount      = true
  }

  disks {
    disk_size    = "20G"
    storage_pool = "local-lvm"
    type         = "scsi"
  }

  network_adapters {
    model  = "virtio"
    bridge = "vmbr0"
  }

  http_directory = "/home/ubuntu/packer-templates/debian/http"
  http_port_min  = 8100
  http_port_max  = 8100

  boot_wait = "8s"
  boot_command = [
    "<down><wait>",
    "<tab><wait2>",
    "auto=true priority=critical ",
    "netcfg/disable_autoconfig=true ",
    "netcfg/get_ipaddress=<IP_VM_BUILD> ",
    "netcfg/get_netmask=255.255.255.0 ",
    "netcfg/get_gateway=<TU_GATEWAY> ",
    "netcfg/get_nameservers=<TU_DNS> ",
    "netcfg/confirm_static=true ",
    "preseed/url=http://<TU_IP_UBUNTU>:8100/preseed.cfg ",
    "hostname=debian-template ",
    "domain=local ",
    "interface=auto ",
    "<enter><wait>"
  ]

  ssh_username           = "xxxxxxxxxx"
  ssh_password           = "xxxxxxxxxxxx"
  ssh_host               = "<IP_VM_BUILD>"
  ssh_timeout            = "90m"
  ssh_handshake_attempts = 200
  ssh_port               = 22

  template_name        = "debian-13-template"
  template_description = "Debian 13 template creado con Packer y n8n"
}

build {
  sources = ["source.proxmox-iso.debian"]

  provisioner "shell" {
    inline = [
      "echo 'Template listo'"
    ]
  }
}
