# Gota-e-Watt-oat- (Gota & Watt)

Aplicativo Flutter para acompanhar ações cotidianas de economia de água e energia.

## O que o app faz

- Registra ações e a economia estimada por realização, em litros ou kWh.
- Permite concluir e remover ações.
- Mantém os registros no dispositivo quando o aplicativo é fechado.
- Exibe o total estimado de água e energia economizadas pelas ações concluídas.

Os valores de economia são estimativas informadas pela pessoa usuária, não medições
automáticas de consumo.

## Persistência

O serviço `ArmazenamentoAcoes` transforma a lista de ações em JSON e grava o texto
localmente usando `shared_preferences`. Na abertura do app, ele lê esse texto,
recria as ações e mostra os registros salvos. As etapas estão comentadas no código
em `lib/services/armazenamento_acoes.dart`.

## Executar e validar

```shell
flutter pub get
flutter run
flutter test
flutter analyze
```

Para gerar o APK Android:

```shell
flutter build apk
```

O arquivo gerado fica em `build/app/outputs/flutter-apk/app-release.apk`.

## OAT

Antes da entrega, a dupla deve completar a documentação em PDF com seus nomes,
explicar o problema e a solução com as próprias palavras, incluir capturas das
telas como evidência e informar o link do repositório. O PDF do enunciado também
pede instruções de instalação do APK e a explicação de como os dados são salvos e
carregados.
