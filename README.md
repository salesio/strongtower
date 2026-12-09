# Strong Tower Real Estate

Portal imobiliário da **Strong Tower Real Estate** (Maputo, Moçambique), construído em
Flutter a partir de uma única base de código para **Web**, **Android** e **iOS**.

## Funcionalidades (Fase 1)

- Início com pesquisa rápida (negócio, tipo, localização), estatísticas, tipos de
  imóvel, destaques, bairros, valores e testemunhos.
- Portefólio com pesquisa por texto, filtros (negócio, tipo, localização, preço
  máximo, quartos, comodidades), ordenação e chips de filtros ativos.
- Página de detalhe com galeria, especificações, comodidades, mapa
  **OpenStreetMap**, cartão do consultor (chamada, WhatsApp e email) e imóveis
  semelhantes.
- Favoritos guardados em memória durante a sessão.
- Sobre nós (história, valores, equipa) e Contacto (formulário validado e canais
  directos).
- Interface 100% em português de Moçambique, com preços em Meticais (`MT`).

Os dados dos imóveis são **demonstrativos** (`lib/core/data/demo_properties.dart`),
com imagens do Unsplash, até à integração com o backend na Fase 2.

## Stack

| Área | Escolha |
| --- | --- |
| Framework | Flutter 3.44 / Dart 3.12 |
| Estado | Riverpod 3 |
| Rotas | go_router (ShellRoute) |
| Tipografia | Google Fonts — Playfair Display + Manrope |
| Imagens | cached_network_image |
| Mapas | flutter_map + OpenStreetMap |
| Ligações externas | url_launcher |
| Formatação | intl |

## Estrutura

```
lib/
  app.dart                 MaterialApp.router, tema e localização
  main.dart                ProviderScope
  core/
    data/                  dados demo e conteúdo do site
    models/                Property, Agent
    router/                app_router.dart
    state/                 favoritos e filtros (Riverpod)
    theme/                 cores e tema Material 3
    utils/                 responsividade e formatação (MT)
    widgets/               shell, footer, cartões, grelha, mapa, banner…
  features/
    home/ properties/ property_detail/ favorites/ about/ contact/
assets/images/logo.png     logótipo da marca
```

## Executar

```bash
flutter pub get
flutter run -d chrome        # desenvolvimento web
flutter run -d android       # Android (dispositivo/emulador)
flutter run -d ios           # iOS (macOS + Xcode)
```

Build web de produção:

```bash
flutter build web --release
```

O resultado fica em `build/web` (pode ser servido com qualquer servidor estático).

## Publicar no GitHub Pages

O repositório é público e o site é publicado a partir da branch `gh-pages`:

- **Online:** https://salesio.github.io/strongtower/
- **Código:** https://github.com/salesio/strongtower (`main`)

Como a conta GitHub tem o Actions desativado, o deploy é manual a partir desta
máquina (o script recompila com `--base-href /strongtower/` e força-push de
`build/web` para a branch `gh-pages`):

```powershell
powershell -ExecutionPolicy Bypass -File tool/deploy_web.ps1
```

Aguarde 1–2 minutos após o push para o Pages servir a nova versão. Faça push
para `main` separadamente para guardar o código-fonte.

## Qualidade

```bash
flutter analyze
flutter test
```

## Próximas fases

1. **Backend (Fase 2)** — Supabase (Postgres + PostGIS): tabelas `properties`,
   `agents`, `favorites`, `leads`, autenticação e painel de administração para
   gestão de anúncios.
2. **Mapas e pesquisa geográfica** — consultas por raio e filtros por bairro com
   PostGIS; cache offline de leitura.
3. **Notificações push (Fase 3)** e versão inglesa da interface.

## Marca

Cores principais: `#C6862B` (âmbar), `#9E6A1E` (âmbar escuro), `#1E2321` (tinta),
`#F8F6F2` (fundo), `#E8E3DA` (linha). Contactos oficiais:
`+258 87 872 0015` · `comercial@strongtower.obiuba.com` ·
Bairro Polana Cimento, Maputo.
