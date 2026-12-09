# AGENTS.md

Orientações para agentes de código que trabalhem neste repositório.

## Contexto

- App Flutter (web + Android + iOS) da Strong Tower Real Estate, em Maputo.
- Idioma da interface: **português de Moçambique (pt-MZ)** nas respostas ao
  utilizador; código e nomes de API em inglês.
- Preços sempre em Meticais, formatados com `formatMeticais` / `formatPrice`
  (`lib/core/utils/formatters.dart`).
- Dados da Fase 1 são demo (`lib/core/data/demo_properties.dart`); não há
  backend ainda.

## Comandos

```bash
flutter pub get
flutter analyze          # deve terminar sem issues
flutter test             # testes de formatação e filtros
flutter run -d chrome
flutter build web --release
powershell -ExecutionPolicy Bypass -File tool/deploy_web.ps1  # publica em salesio.github.io/strongtower via branch gh-pages
```

## Convenções

- Estado com Riverpod (`Notifier` / `NotifierProvider`), navegação com
  `go_router` (`context.go`).
- Tema/cores em `lib/core/theme`; não usar cores hardcoded fora da paleta.
- Usar `.withValues(alpha: …)` (não `withOpacity`).
- Widgets partilhados em `lib/core/widgets`; páginas em `lib/features/<área>`.
- Layout responsivo com `context.isMobile / isTablet / isDesktop` e `Wrap` +
  `LayoutBuilder` para grelhas (não usar `GridView` com alturas fixas).
- Mapas com `flutter_map` e tiles do OpenStreetMap; manter a atribuição
  “© OpenStreetMap” visível.
- Google Fonts: Playfair Display para títulos editoriais, Manrope para corpo/UI.

## Próximo marco

Integração com Supabase (Fase 2): Postgres/PostGIS para imóveis e pesquisa
geográfica, autenticação, favoritos persistidos e painel de administração.
Manter a camada de dados isolada para trocar os dados demo por repositórios sem
alterar as páginas.
