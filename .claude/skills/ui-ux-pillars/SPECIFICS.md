# SPECIFICS: youversion-platform-sdk-dart

Regras específicas deste projeto, que estendem a skill compartilhada (`SKILL.md` e `references/`, sincronizados do gatehouse `main`).

## Regras do projeto (acima da skill compartilhada)
- Atalhos de teclado: documentados, desligáveis e sem colidir com atalhos do navegador ou do sistema (use Alt+dígito, não Ctrl+dígito).
- `Hero`: verifique `HeroController` por navegador ao usar rotas aninhadas ou de shell.
- Controles customizados: `Semantics` com label, `button`, `selected` e `expanded`, conforme o caso.
- Alvos de toque customizados (`GestureDetector`, `InkWell` com tamanho fixo) atingem 48 dp.

## Saída
- Use o rótulo `NÃO VERIFICADO` para o que for julgado só lendo o código.
