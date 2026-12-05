"""Monta uma única source executável a partir dos arquivos versionados, sem rede."""
from pathlib import Path
root = Path(__file__).resolve().parents[1]
entry = (root / 'Sistemas/entrada-base.lua.txt').read_text(encoding='utf-8')
ui = (root / 'GUI/interface.lua').read_text(encoding='utf-8')
module_dir = root / 'Funcoes/Principal/Implementacoes'
modules = ['IndicadorDaBola', 'ESPDePulo', 'Linhas', 'Principal']
parts = ['-- Gerado por Ferramentas/gerar_bundle.py; editar os arquivos de origem.\n', entry, '\nlocal factories={}\n']
for module in modules:
    source = (module_dir / (module + '.lua')).read_text(encoding='utf-8')
    parts.extend([f"factories['{module}']=(function()\n", source, '\nend)()\n'])
parts.extend(['\nlocal function runGui(...)\n', ui, "\nend\nlocal ran,problem=pcall(runGui,boot,factories)\nif not ran then boot.cancel();warn('[Daishyn] Falha ao iniciar a interface: '..tostring(problem)) end\n"])
(root / 'interface.lua').write_text(''.join(parts), encoding='utf-8')
