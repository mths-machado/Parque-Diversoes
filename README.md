# Parque-Diversoes - Gerenciamento de Atrações

Aplicativo Flutter desenvolvido para a disciplina **CMP2304 (Tecnologia de Construção de Software I)**, que realiza o CRUD completo (listar, cadastrar, editar e excluir) de atrações de um parque de diversões consumindo uma API REST.

---

## Tecnologias Utilizadas

- **Flutter / Dart** — Interface construída com Material Design 3 utilizando `StatefulWidget` e gerenciamento de estado local com `setState`.
- **Pacote [`http`](https://pub.dev/packages/http)** — Comunicação com a API REST via requisições `GET`, `POST`, `PUT` e `DELETE`.
- **[`json-server`](https://github.com/typicode/json-server)** — Simulação de uma API REST local a partir de um arquivo JSON durante o desenvolvimento.

---

## Estrutura de Pastas do Projeto

```text
lib/
├── main.dart                     # Ponto de entrada do app, configuração do tema Material 3 e tela inicial
├── models/
│   └── atracao.dart              # Modelo Atracao com conversão fromJson/toJson e suporte a id numérico ou string
├── services/
│   └── atracao_service.dart      # Camada de comunicação HTTP (listar, criar, atualizar e excluir atrações)
└── screens/
    ├── lista_screen.dart         # Tela principal com listagem em cards, pull-to-refresh e ação de exclusão
    └── form_screen.dart          # Tela de formulário reutilizável para cadastro e edição com validação de campos
```

---

## Configuração da URL da API

Por padrão, o aplicativo aponta para `http://localhost:3000/atracoes`, endereço ideal para executar o projeto no **desktop Linux** com o `json-server` rodando na mesma máquina.

Caso execute o aplicativo no **emulador Android**, utilize o endereço `http://10.0.2.2:3000/atracoes` (no emulador Android, `10.0.2.2` redireciona para o `localhost` da máquina hospedeira).

Para alterar o endereço da API, edite a constante `baseUrl` no arquivo `lib/services/atracao_service.dart`:

```dart
class AtracaoService {
  // no emulador Android, use: http://10.0.2.2:3000/atracoes
  static const String baseUrl = 'http://localhost:3000/atracoes';
  ...
}
```

---

## Pré-requisitos

- **Flutter SDK** instalado e configurado no ambiente (verifique com `flutter doctor`).
- **Node.js** e **npx** instalados (necessários para executar a API local de teste com `json-server`).

---

## Como Executar o Projeto (Passo a Passo)

### Passo 1: Subir a API de teste local

1. Na raiz do projeto (ou em uma pasta de sua preferência), crie um arquivo `db.json` inicial com a estrutura esperada pela aplicação:

```json
{
  "atracoes": [
    {
      "id": "1",
      "nome": "Montanha-Russa Relampago",
      "categoria": "Radical",
      "alturaMinima": 140
    },
    {
      "id": "2",
      "nome": "Roda-Gigante Panoramica",
      "categoria": "Familiar",
      "alturaMinima": 90
    },
    {
      "id": "3",
      "nome": "Barco Viking",
      "categoria": "Aventura",
      "alturaMinima": 120
    }
  ]
}
```

2. No terminal, dentro da pasta onde está o `db.json`, inicie o `json-server` com o comando abaixo:

```bash
npx json-server --watch db.json --port 3000 --host 0.0.0.0
```

> Mantenha esse terminal aberto enquanto utiliza o aplicativo. A API ficará disponível em `http://localhost:3000/atracoes`.

### Passo 2: Instalar as dependências e rodar o aplicativo

Em outro terminal, na pasta raiz do projeto Flutter:

1. Instale as dependências listadas no `pubspec.yaml`:

```bash
flutter pub get
```

2. Execute o aplicativo na plataforma desejada:

- **Desktop Linux:**

```bash
flutter run -d linux
```

- **Emulador ou dispositivo Android** (lembre-se de ajustar `baseUrl` em `lib/services/atracao_service.dart` para `http://10.0.2.2:3000/atracoes` no emulador):

```bash
flutter run
```

---

## Funcionalidades Implementadas

- **Listagem de atrações (`GET /atracoes`):** exibe todas as atrações em cards estilizados com nome, categoria e altura mínima, incluindo atualização por gesto (*pull-to-refresh*), estado de carregamento, mensagem para lista vazia e tratamento de erros com opção de tentar novamente.
- **Cadastro de nova atração (`POST /atracoes`):** formulário acessado pelo botão flutuante (`+ Nova Atração`) com validação de campos obrigatórios e verificação de número inteiro maior que zero para a altura mínima.
- **Edição de atração existente (`PUT /atracoes/:id`):** acionada ao tocar no card ou no ícone de lápis, preenchendo os dados atuais da atração no formulário e salvando as alterações na API.
- **Exclusão de atração (`DELETE /atracoes/:id`):** acionada pelo ícone de lixeira com exibição de diálogo (`AlertDialog`) para confirmação antes de remover o registro na API.

---

## Autor

**Matheus Machado Oliveira**
