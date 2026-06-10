# 🚀 Infraestructura Automatizada con n8n, Packer y Proxmox VE

![n8n](https://img.shields.io/badge/n8n-Workflow%20Automation-orange?logo=n8n)
![Packer](https://img.shields.io/badge/Packer-HashiCorp-blue?logo=hashicorp)
![Proxmox](https://img.shields.io/badge/Proxmox-VE%208.4-E57000?logo=proxmox)
![Debian](https://img.shields.io/badge/Debian-13%20Trixie-A81D33?logo=debian)
![License](https://img.shields.io/badge/License-MIT-green)

> Automatización completa del ciclo de vida de templates de máquinas virtuales en Proxmox, orquestado por n8n y construido con HashiCorp Packer. Incluye instalación desatendida de Debian 13, gestión segura de credenciales y notificaciones automáticas por email.

---

## 📋 Tabla de Contenidos

- [Descripción](#-descripción)
- [Arquitectura](#-arquitectura)
- [Tecnologías](#-tecnologías)
- [Requisitos previos](#-requisitos-previos)
- [Estructura del proyecto](#-estructura-del-proyecto)
- [Configuración del ambiente](#-configuración-del-ambiente)
- [Uso](#-uso)
- [Flujo n8n](#-flujo-n8n)
- [Resultados](#-resultados)
- [Seguridad](#-seguridad)
- [Autor](#-autor)

---

## 📖 Descripción

Este proyecto automatiza la creación de templates de máquinas virtuales en **Proxmox VE** usando:

- **n8n** como orquestador del flujo de trabajo
- **HashiCorp Packer** para construir la imagen de la VM
- **Preseed** para la instalación desatendida de Debian 13
- **Gmail SMTP** para notificaciones automáticas de éxito o fallo

El proceso completo corre de forma autónoma en ~50 minutos sin intervención humana, al final del cual Proxmox tiene un template de Debian 13 listo para clonar.

---

## 🏗 Arquitectura

```
┌─────────────────────────────────────────────────────┐
│              VMware Workstation (Host)               │
│                                                     │
│  ┌──────────────────────┐  ┌──────────────────────┐ │
│  │    Proxmox VE 8.4    │  │   Ubuntu Server      │ │
│  │   PROXMOX_HOST_IP    │  │   UBUNTU_HOST_IP     │ │
│  │                      │  │                      │ │
│  │  ┌────────────────┐  │  │  ┌────────────────┐  │ │
│  │  │ VM temporal    │◄─┼──┼──│      n8n       │  │ │
│  │  │ debian-build   │  │  │  │   port 5678    │  │ │
│  │  │ VM_BUILD_IP    │  │  │  └────────────────┘  │ │
│  │  └───────┬────────┘  │  │  ┌────────────────┐  │ │
│  │          │ convierte │  │  │     Packer     │  │ │
│  │  ┌───────▼────────┐  │  │  │ proxmox plugin │  │ │
│  │  │    Template    │  │  │  └────────────────┘  │ │
│  │  │ debian-13-tpl  │  │  └──────────────────────┘ │
│  │  └────────────────┘  │                           │
│  └──────────────────────┘                           │
│                                                     │
│              VMnet NAT — SUBNET_CIDR                │
└─────────────────────────────────────────────────────┘
```

> Las IPs reales se configuran en `secret.pkrvars.hcl` y `preseed.cfg` de tu entorno local.

---

## 🛠 Tecnologías

| Herramienta | Versión | Función |
|---|---|---|
| n8n | Latest | Orquestación del flujo |
| HashiCorp Packer | Latest | Construcción de imagen |
| Proxmox VE | 8.4 | Hipervisor destino |
| Debian | 13 Trixie | Sistema operativo |
| Ubuntu Server | 22.04 LTS | Host de n8n y Packer |
| VMware Workstation | Pro | Virtualización del lab |

---

## ✅ Requisitos previos

- VMware Workstation con red interna configurada en modo **NAT**
- Proxmox VE 8.4 instalado como VM en VMware
- Ubuntu Server instalado como VM en VMware
- n8n instalado en Ubuntu (`npm install -g n8n`)
- Packer instalado en Ubuntu con el plugin oficial de Proxmox
- ISO de Debian 13 descargado en el storage local de Proxmox
- API Token de Proxmox con rol `PVEAdmin`
- Cuenta de Gmail con App Password habilitado

---

## 📁 Estructura del proyecto

```
infraestructura-automatizada-proxmox/
│
├── packer/
│   ├── debian.pkr.hcl              # Configuración principal de Packer
│   ├── secret.pkrvars.hcl.example  # Plantilla de variables sensibles
│   └── http/
│       └── preseed.cfg             # Instalación desatendida de Debian
│
├── n8n/
│   └── workflow.json               # Flujo exportado de n8n
│
├── scripts/
│   └── setup-proxmox-token.sh      # Script para configurar el API token
│
├── .gitignore
└── README.md
```

---

## ⚙️ Configuración del ambiente

### 1. Clonar el repositorio

```bash
git clone https://github.com/Socap21/infraestructura-automatizada-proxmox.git
cd infraestructura-automatizada-proxmox
```

### 2. Configurar variables sensibles

```bash
cp packer/secret.pkrvars.hcl.example packer/secret.pkrvars.hcl
nano packer/secret.pkrvars.hcl
chmod 600 packer/secret.pkrvars.hcl
```

Contenido del archivo:

```hcl
proxmox_url          = "https://<TU_IP_PROXMOX>:8006/api2/json"
proxmox_token_id     = "root@pam!packer-token"
proxmox_token_secret = "<TU_TOKEN_SECRET>"
proxmox_node         = "pve"
```

> ⚠️ Este archivo está en `.gitignore` — nunca se subirá a GitHub.

### 3. Ajustar IPs en preseed y HCL

En `packer/http/preseed.cfg`:

```
d-i netcfg/get_ipaddress string <IP_VM_BUILD>
d-i netcfg/get_gateway   string <TU_GATEWAY>
d-i netcfg/get_nameservers string <TU_DNS>
```

En `packer/debian.pkr.hcl`:

```hcl
ssh_host = "<IP_VM_BUILD>"
```

### 4. Configurar API Token en Proxmox

```bash
bash scripts/setup-proxmox-token.sh
```

### 5. Descargar ISO en Proxmox

```
Interfaz web Proxmox → Storage 'local' → ISO Images → Download from URL
URL: https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/
```

### 6. Importar flujo en n8n

```
n8n → Menú (···) → Import from file → n8n/workflow.json
```

Reconectar credenciales:
- **SSH Private Key** → llave privada del servidor Ubuntu
- **SMTP account** → Gmail con App Password

---

## 🚀 Uso

### Ejecutar desde n8n

1. Abre n8n en tu servidor Ubuntu
2. Abre el workflow importado
3. Clic en **"Execute workflow"**
4. Espera ~50 minutos
5. Revisa tu email para la notificación de resultado

### Ejecutar Packer directamente

```bash
cd packer/

packer validate \
  -var "iso_url=local:iso/<NOMBRE_ISO>.iso" \
  debian.pkr.hcl

PACKER_LOG=1 PACKER_LOG_PATH=/tmp/packer-debug.log \
packer build \
  -var "iso_url=local:iso/<NOMBRE_ISO>.iso" \
  -var-file="secret.pkrvars.hcl" \
  debian.pkr.hcl
```

---

## 🔄 Flujo n8n

```
Manual Trigger
      ↓
HTTP Request ──── Consulta repositorio oficial Debian
      ↓
Code JavaScript ── Referencia ISO local en Proxmox
      ↓
SSH Execute ─────── packer build (via SSH a Ubuntu)
      ↓           ↓
Email Éxito ✅   Email Error ❌
```

---

## 📊 Resultados

| Métrica | Valor |
|---|---|
| Tiempo total del proceso | ~50 minutos |
| Sistema operativo | Debian GNU/Linux 13 (Trixie) |
| Kernel | 6.12.63+deb13-amd64 |
| Disco | 20 GB |
| Memoria | 2 GB |
| Núcleos | 2 vCPU |

---

## 🔒 Seguridad

| Elemento sensible | Manejo |
|---|---|
| Token secret de Proxmox | Archivo `secret.pkrvars.hcl` excluido por `.gitignore` |
| IPs de la red interna | Configuradas localmente, no hardcodeadas en el repo |
| Credenciales SSH | Almacenadas en el gestor de credenciales de n8n |
| App Password Gmail | Configurado como credencial SMTP en n8n |

> Nunca subas `secret.pkrvars.hcl` ni archivos `.pem` o `.key` al repositorio.

---

## 👨‍💻 Autor

**Oscar Patiño**

[![GitHub](https://img.shields.io/badge/GitHub-Socap21-181717?logo=github)](https://github.com/Socap21)

---

## 📄 Licencia

Este proyecto está bajo la licencia MIT — ver [LICENSE](LICENSE) para más detalles.
