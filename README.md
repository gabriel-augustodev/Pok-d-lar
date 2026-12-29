# 💰 PokeDólar - Pokédex da Cotação

[![Flutter Version](https://img.shields.io/badge/Flutter-3.16+-blue.svg)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-3.2+-0175C2.svg)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Um aplicativo Flutter que combina economia e diversão! O **PokeDólar** converte a cotação atual do dólar (`USD → BRL`) em um número da Pokédex, revelando o Pokémon correspondente — com direito a widget na tela inicial do Android, leitura por voz, modo Shiny, favoritos e simulador.

## 📱 Sobre o Projeto

A cada atualização, o aplicativo:
1. Busca a cotação atual do dólar (`USD → BRL`) e a variação do dia.
2. Converte o valor em um número da Pokédex (ex.: `R$ 5,25 → #0525`).
3. Exibe o Pokémon correspondente com imagem oficial (ou Shiny ✨), tipo, categoria, descrição traduzida e estatísticas base.

### ✨ Funcionalidades

- **💰 Cotação em Tempo Real + Variação**: Integração com a **AwesomeAPI** (exibindo variação percentual do dia `▲`/`▼`), com fallback automático para a **ExchangeRate-API** e monitoramento periódico.
- **📲 Widget na Tela Inicial (Android)**: Widget nativo estilo Pokédex mostrando Pokémon, número e cotação atual, com atualização automática em segundo plano via `WorkManager` e botão **↻** de atualização direta.
- **🔍 Simulador e Busca**: Simule qualquer valor em reais ou busque diretamente um Pokémon pelo número (`1` a `1025`).
- **✨ Modo Shiny e Detalhes**: Alterne para a versão Shiny e expanda altura, peso e barras de status base (`HP`, `Ataque`, `Defesa`, `Atq. Esp.`, `Def. Esp.`, `Velocidade`).
- **❤️ Favoritos e Histórico**: Salve seus Pokémon favoritos localmente (`shared_preferences`), consulte a lista no topo e navegue pelo histórico recente.
- **🔊 Leitura por Voz (TTS)**: Narração em português das informações e descrição do Pokémon (`flutter_tts`).
- **🌗 Tema Claro e Escuro**: Alternância manual na barra superior com persistência da preferência.
- **📤 Compartilhamento e Cache Offline**: Compartilhe a cotação + Pokémon (`share_plus`) e conte com cache local para carregamento rápido e fallback offline.

### 🎯 Como Funciona

| Cotação (R$) | Pokémon # | Pokémon |
|--------------|-----------|---------|
| 1.50 | #0150 | Mewtwo |
| 4.86 | #0486 | Regigigas |
| 5.18 | #0518 | Musharna |
| 5.25 | #0525 | Boldore |
| 9.99 | #0999 | Gimmighoul |

## 📸 Capturas de Tela

<div align="center">
  <img src="screenshots/Screenshot_1.png" alt="Tela Principal da Pokédex" width="300"/>
  <p><em>Tela principal mostrando Boldore (#525) com cotação R$ 5.25</em></p>
  
  <img src="screenshots/Screenshot_2.png" alt="Tela com Pidove" width="300"/>
  <p><em>Exemplo com Pidove (#519) e cotação R$ 5.18</em></p>
</div>

## 🛠️ Tecnologias Utilizadas

- **[Flutter](https://flutter.dev)** & **[Dart](https://dart.dev)**
- **Pacotes Principais**:
  - [`http`](https://pub.dev/packages/http) - Requisições HTTP
  - [`flutter_tts`](https://pub.dev/packages/flutter_tts) - Síntese de voz (Text-to-Speech)
  - [`shared_preferences`](https://pub.dev/packages/shared_preferences) - Cache local, favoritos e preferências
  - [`share_plus`](https://pub.dev/packages/share_plus) - Compartilhamento nativo
- **Android Nativo (Widget)**:
  - `AppWidgetProvider` + `WorkManager` (`androidx.work:work-runtime-ktx`) + `MethodChannel`
- **APIs Integradas**:
  - [AwesomeAPI](https://docs.awesomeapi.com.br/api-de-moedas) - Cotação `USD-BRL` em tempo real e variação %
  - [ExchangeRate-API](https://exchangerate-api.com) - Fallback de cotação
  - [PokéAPI](https://pokeapi.co) - Dados, sprites (normal/shiny) e estatísticas dos Pokémon
  - [MyMemory](https://mymemory.translated.net), [Lingva](https://lingva.ml) e [LibreTranslate](https://libretranslate.com) - Tradução automática com fallback em cascata

## 📋 Pré-requisitos

- Flutter SDK (compatível com Dart `>=3.2.0 <4.0.0`)
- Android Studio / SDK Android ou VS Code

## 🚀 Como Executar

1. **Clone o repositório**
   ```bash
   git clone https://github.com/gabriel-augustodev/Pok-d-lar.git
   ```
2. **Acesse a pasta do projeto**
   ```bash
   cd Pok-d-lar
   ```
3. **Instale as dependências**
   ```bash
   flutter pub get
   ```
4. **Execute o aplicativo**
   ```bash
   flutter run
   ```

## 📁 Estrutura do Projeto

```text
lib/
├── main.dart
├── models/
│   ├── exchange_rate_model.dart
│   └── pokemon_model.dart
├── screens/
│   └── home_screen.dart
├── services/
│   ├── exchange_service.dart
│   ├── home_widget_service.dart
│   ├── pokemon_service.dart
│   ├── storage_service.dart
│   ├── translation_service.dart
│   └── tts_service.dart
├── theme/
│   └── app_theme.dart
├── utils/
│   ├── constants.dart
│   └── helpers.dart
└── widgets/
    ├── control_buttons.dart
    ├── custom_error_widget.dart
    ├── exchange_card.dart
    ├── lights_decorative.dart
    ├── loading_widget.dart
    ├── pokedex_app_bar.dart
    └── pokedex_card.dart
android/app/src/main/kotlin/com/example/pokedolar/
├── MainActivity.kt
├── PokedolarWidgetProvider.kt
└── PokedolarWidgetWorker.kt
test/
└── widget_test.dart
screenshots/
├── Screenshot_1.png
├── Screenshot_2.png
pubspec.yaml
README.md
LICENSE
```

## 🔧 Personalização

### Limites da Pokédex
O aplicativo suporta Pokémon de `#001` a `#1025`. Valores fora desse intervalo são ajustados automaticamente em `lib/utils/constants.dart`.

### APIs de Tradução
Quando a PokéAPI não retorna descrição/categoria em português, o sistema tenta em sequência:
1. MyMemory
2. Lingva
3. LibreTranslate

Caso todas falhem, mantém o texto original em inglês.

## 🤝 Contribuindo

Contribuições são sempre bem-vindas! Veja como ajudar:

1. Faça um **fork** do projeto
2. Crie uma **branch** para sua feature (`git checkout -b feature/AmazingFeature`)
3. **Commit** suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. **Push** para a branch (`git push origin feature/AmazingFeature`)
5. Abra um **Pull Request**

### Ideias para Contribuições
- Adicionar animações de transição entre Pokémon
- Suporte a widget no iOS (WidgetKit)
- Gráfico histórico da cotação do dólar
- Suporte a outras moedas (EUR, GBP, BTC)

## 📄 Licença

Este projeto está licenciado sob a Licença MIT - veja o arquivo [LICENSE](LICENSE) para detalhes.

## ✨ Agradecimentos

- [PokéAPI](https://pokeapi.co) pela base de dados Pokémon
- [AwesomeAPI](https://docs.awesomeapi.com.br/api-de-moedas) e [ExchangeRate-API](https://exchangerate-api.com) pelas APIs de câmbio
- [MyMemory](https://mymemory.translated.net), [Lingva](https://lingva.ml) e [LibreTranslate](https://libretranslate.com) pelas APIs de tradução

## 📞 Contato

**Gabriel Augusto**
- GitHub: [@gabriel-augustodev](https://github.com/gabriel-augustodev)
- Email: [Gmail](mailto:gabrielaugustofmaia@gmail.com)

---

<div align="center">
  <strong>⭐ Se você gostou do projeto, não esqueça de deixar uma estrela! ⭐</strong>
  <br>
  <sub>Feito com ❤️ e muito café</sub>
</div>
