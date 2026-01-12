#!/bin/bash

echo "🚀 Verificando configuración de Neovim + Lombok para Java..."
echo

# 1. Verificar que JDTLS está instalado
echo "✓ Verificando JDTLS..."
if nvim --headless -c "lua print(require('mason-registry').get_package('jdtls'):get_install_path())" -c "qa" 2>/dev/null; then
	echo "✅ JDTLS está instalado correctamente"
else
	echo "❌ JDTLS no está instalado. Ejecutá: MasonInstall jdtls"
fi

# 2. Verificar Lombok en Maven repo
echo
echo "✓ Verificando Lombok..."
LOMBOK_JAR=$(find ~/.m2/repository/org/projectlombok/lombok -name "lombok-*.jar" ! -name "*-sources.jar" | sort -V | tail -1)
if [ -n "$LOMBOK_JAR" ]; then
	echo "✅ Lombok encontrado: $LOMBOK_JAR"
else
	echo "❌ Lombok no encontrado en ~/.m2/repository"
fi

# 3. Verificar Treesitter parsers
echo
echo "✓ Verificando Treesitter parsers..."
nvim --headless -c "TSInstallInfo java" -c "qa" 2>/dev/null
echo "✅ Treesitter para Java debería estar disponible"

# 4. Verificar configuración
echo
echo "✓ Verificando archivos de configuración..."
if [ -f "$HOME/.config/nvim/lua/plugins/java.lua" ]; then
	echo "✅ Configuración Java presente"
else
	echo "❌ No se encuentra configuración Java"
fi

if [ -f "$HOME/.config/nvim/lua/config/jdtls.lua" ]; then
	echo "✅ Configuración JDTLS personalizada presente"
else
	echo "❌ No se encuentra configuración JDTLS personalizada"
fi

echo
echo "🎯 Próximos pasos:"
echo "1. Reiniciá Neovim completamente: nvim --clean"
echo "2. Navegá al proyecto: cd /home/ale/projects/trabajo/fixriver/cocreadores-academia"
echo "3. Abrí un archivo .java para activar JDTLS"
echo "4. Verificá que Lombok funcione con getters/setters"
echo
echo "🔧 Si tenés problemas, ejecutá:"
echo "  - :LspInfo (para ver el estado del LSP)"
echo "  - :Mason (para instalar herramientas)"
echo "  - :TSInstall java (para instalar parser de Java)"
