# Rádio Comunitária

Aplicativo Flutter para cadastrar e gerenciar a programação de uma rádio comunitária.

## Recursos

- Lista de programas com apresentador e horário.
- Cadastro de novos programas.
- Edição sem duplicar o registro.
- Exclusão com confirmação.
- Validação para impedir campos vazios ou preenchidos apenas com espaços.
- Atualização imediata da lista após cada operação.

Os dados ficam em memória e são reiniciados ao fechar o aplicativo. O projeto não usa banco de dados, API ou autenticação.

## Executar

Com o Flutter instalado, na raiz do projeto:

```sh
flutter pub get
flutter run
```

O registro inicial de demonstração é **Notícias**, apresentado por **João**, às **8h**.
