#!/bin/bash
# Script para configurar el API Token de Proxmox para Packer
# Ejecutar en el shell de Proxmox como root

echo "=== Configurando API Token de Proxmox para Packer ==="

# Crear token
echo "[1/3] Creando token packer-token..."
pveum user token add root@pam packer-token --privsep=0

# Asignar permisos PVEAdmin
echo "[2/3] Asignando rol PVEAdmin..."
pveum acl modify / --token 'root@pam!packer-token' --role PVEAdmin

# Verificar
echo "[3/3] Verificando configuracion..."
pveum acl list

echo ""
echo "=== Token configurado exitosamente ==="
echo "Copia el token secret generado y pegalo en secret.pkrvars.hcl"
