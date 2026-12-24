# Modelagem de Banco de Dados — E-commerce

## 1. Contexto e objetivo

Projeto desenvolvido para o desafio **Refinando um Projeto Conceitual de Banco de Dados — E-commerce**, da DIO. O objetivo é representar as operações de uma plataforma de comércio eletrônico, contemplando cadastro de clientes, produtos, fornecedores, pedidos, estoque, pagamentos e entregas.

A plataforma comercializa seus produtos diretamente, sem vendedores terceiros (marketplace). O modelo foi elaborado no **DBDesigner.net**, partindo da narrativa do desafio e representando os conceitos do domínio por meio de uma estrutura lógica relacional, com atributos, tipos de dados, chaves primárias e estrangeiras.

## 2. Entidades e atributos

| Entidade | Atributos | Finalidade |
|---|---|---|
| `Cliente` | id_cliente, email, telefone, data_cadastro | Centralizar os dados comuns aos clientes. |
| `Pessoa_Fisica` | id_cliente, nome, cpf | Identificar clientes pessoa física. |
| `Pessoa_Juridica` | id_cliente, razao_social, cnpj | Identificar clientes pessoa jurídica. |
| `Endereco` | id_endereco, id_cliente, logradouro, numero, complemento, bairro, cidade, estado, cep | Cadastrar os endereços dos clientes. |
| `Pedido` | id_pedido, id_cliente, id_endereco, data_pedido, status_pedido, valor_frete, valor_total, data_cancelamento | Registrar e acompanhar as compras. |
| `Fornecedor` | id_fornecedor, razao_social, cnpj, email, telefone | Cadastrar os fornecedores dos produtos. |
| `Produto` | id_produto, id_fornecedor, nome, descricao, preco, peso, ativo | Manter o catálogo de produtos comercializados. |
| `Item_Pedido` | id_pedido, id_produto, quantidade, preco_unitario, desconto | Registrar os produtos adquiridos e seus valores negociados. |
| `Estoque` | id_estoque, nome, localizacao | Identificar os locais de armazenamento. |
| `Produto_Estoque` | id_produto, id_estoque, quantidade, estoque_minimo | Controlar os saldos e níveis mínimos por produto e local. |
| `Pagamento` | id_pagamento, id_pedido, tipo_pagamento, valor_pagamento, status_pagamento, data_pagamento | Registrar os pagamentos associados aos pedidos. |
| `Entrega` | id_entrega, id_pedido, status_entrega, codigo_rastreio, data_envio, data_entrega | Acompanhar o envio e a entrega dos pedidos. |

## 3. Relacionamentos e cardinalidades

| Entidade principal | Entidade dependente | Cardinalidade | Regra |
|---|---|---|---|
| Cliente | Pessoa_Fisica | 1:0..1 | Um cliente pode ser pessoa física. |
| Cliente | Pessoa_Juridica | 1:0..1 | Um cliente pode ser pessoa jurídica. |
| Cliente | Endereco | 1:N | Um cliente pode cadastrar vários endereços; cada endereço pertence a um cliente. |
| Cliente | Pedido | 1:N | Um cliente pode realizar vários pedidos; cada pedido pertence a um cliente. |
| Endereco | Pedido | 1:N | Um endereço pode ser utilizado em vários pedidos; cada pedido possui um endereço de entrega. |
| Fornecedor | Produto | 1:N | Um fornecedor pode fornecer vários produtos; cada produto possui um fornecedor. |
| Pedido | Item_Pedido | 1:N | Um pedido confirmado deve conter ao menos um item. |
| Produto | Item_Pedido | 1:N | Um produto pode constar em vários pedidos. |
| Produto | Produto_Estoque | 1:N | Um produto pode estar armazenado em diferentes locais. |
| Estoque | Produto_Estoque | 1:N | Um local de estoque pode armazenar vários produtos. |
| Pedido | Pagamento | 1:N | Um pedido pode possuir zero ou vários registros de pagamento. |
| Pedido | Entrega | 1:0..1 | Um pedido pode possuir no máximo uma entrega. |

Os relacionamentos N:M entre pedidos e produtos e entre produtos e estoques são resolvidos pelas entidades associativas `Item_Pedido` e `Produto_Estoque`.

A especialização de Cliente em Pessoa_Fisica e Pessoa_Juridica é **total e disjunta**: todo cliente deve pertencer a exatamente um dos subtipos. Essa regra é conceitual e exige validação adicional na implementação.

## 4. Chaves e integridade referencial

As entidades principais possuem identificadores inteiros como chaves primárias. Os subtipos `Pessoa_Fisica` e `Pessoa_Juridica` utilizam `id_cliente` simultaneamente como chave primária e estrangeira, herdando a identidade de Cliente.

As entidades associativas possuem chaves primárias compostas:

- `Item_Pedido`: (`id_pedido`, `id_produto`).
- `Produto_Estoque`: (`id_produto`, `id_estoque`).

Cada componente dessas chaves também é uma chave estrangeira para a entidade correspondente. A combinação impede a repetição do mesmo produto em um pedido ou local de estoque. As chaves estrangeiras das tabelas associativas e dos subtipos não devem possuir incremento automático.

CPF e CNPJ dos respectivos subtipos devem ser obrigatórios e únicos. `Entrega.id_pedido` deve ser uma FK obrigatória e única para limitar a entrega a um registro por pedido. `Pagamento.id_pedido` não deve ser único, permitindo múltiplos pagamentos. Quantidades de itens devem ser positivas; saldos de estoque, preços, fretes e descontos devem respeitar seus domínios. Valores monetários devem ser armazenados em DECIMAL.

## 5. Fluxo operacional

1. Cadastrar o cliente como pessoa física ou jurídica e registrar seus endereços.
2. Cadastrar fornecedores, produtos e locais de estoque.
3. Registrar a disponibilidade dos produtos por local de armazenamento.
4. Criar o pedido, selecionar o endereço de entrega e adicionar os produtos desejados.
5. Registrar quantidades, preços negociados, descontos e frete.
6. Calcular o valor total e registrar os pagamentos do pedido.
7. Após a confirmação conforme as regras comerciais, preparar o envio e registrar a entrega e seu código de rastreio.
8. Acompanhar os status do pedido, pagamento e entrega até a conclusão ou eventual cancelamento.

Exemplos de status de pedido: Aberto, Aguardando pagamento, Confirmado, Enviado, Concluído e Cancelado. Os status de pagamento e entrega são independentes, pois representam etapas operacionais distintas. Datas de cancelamento, pagamento, envio e entrega podem permanecer nulas até a ocorrência dos respectivos eventos.

## 6. Composição do valor do pedido

O valor dos produtos corresponde à soma de `quantidade × preco_unitario − desconto` de cada registro de `Item_Pedido`, considerando o desconto como valor monetário total da linha.

```text
Subtotal dos produtos = Soma dos valores líquidos dos itens
Valor total do pedido = Subtotal dos produtos + Valor do frete
```

Exemplo: duas unidades de um produto de R$ 100,00, com desconto total de R$ 20,00 na linha, e um produto de R$ 50,00, com frete de R$ 15,00, resultam em um pedido de R$ 245,00.

O preço de `Produto` representa o valor vigente no catálogo, enquanto `Item_Pedido.preco_unitario` preserva o valor negociado na compra. O frete registrado em Pedido preserva o valor aplicado ao endereço selecionado. O `valor_total` é derivado e foi mantido para representar o total comercial do pedido; sua consistência deverá ser garantida por regras transacionais da aplicação ou do banco de dados.

## 7. Premissas e decisões de modelagem

- A plataforma é a única vendedora; fornecedores não atuam como vendedores terceiros.
- Cada produto possui um único fornecedor no modelo adotado.
- Os dados comuns dos clientes ficam em Cliente, enquanto CPF, CNPJ e informações específicas ficam nos respectivos subtipos. Não é permitido cadastrar um mesmo cliente simultaneamente nos dois subtipos.
- Um cliente pode possuir vários endereços e realizar vários pedidos. O endereço escolhido deve pertencer ao cliente responsável pelo pedido.
- O cálculo do frete considera o endereço de entrega; o algoritmo de tarifação não foi modelado.
- Produtos iguais em um mesmo pedido são agrupados pela quantidade, com um preço unitário por combinação. O desconto foi interpretado como valor total do item.
- O estoque é controlado por produto e local, com saldo e nível mínimo. Não há controle de movimentações, reservas ou histórico de estoque.
- A possibilidade de utilizar mais de uma forma de pagamento foi interpretada como múltiplos registros de pagamento por pedido. Não existe cadastro independente de meios de pagamento reutilizáveis pelo cliente.
- Cada pedido possui no máximo uma entrega. Entregas fracionadas não foram contempladas.
- O cancelamento é registrado pelo status e pela data de cancelamento. Estornos e reembolsos não possuem controle próprio.
- A narrativa prevê prazo de devolução. O modelo atual não registra solicitações de devolução nem a data-limite; uma política de prazo fixo poderia ser aplicada a partir da data de entrega. O controle completo de devoluções permanece como extensão futura.

## 8. Normalização e limitações

A separação entre cadastros, pedidos e entidades associativas reduz redundâncias e permite representar relacionamentos N:M. Os atributos específicos de cada tipo de cliente permanecem nos subtipos, enquanto os dados comuns ficam na entidade Cliente. Quantidade, preço negociado e desconto dependem da combinação entre pedido e produto; quantidade em estoque e estoque mínimo dependem da combinação entre produto e local.

A repetição de preços de catálogo e preços negociados é intencional, pois representam fatos distintos. O total armazenado é uma informação derivada e exige controle de consistência.

As chaves primárias e estrangeiras não garantem isoladamente a especialização total e disjunta, a presença de itens em pedidos confirmados, a correspondência entre o cliente e o endereço selecionado, a disponibilidade de estoque ou a consistência dos pagamentos. A preservação do endereço histórico também exige impedir alterações que afetem pedidos anteriores ou armazenar uma versão do endereço utilizado.

O modelo não implementa cadastro prévio de meios de pagamento nem controle completo de devoluções, conforme as limitações descritas na seção anterior. As restrições de domínio e as regras operacionais deverão ser implementadas e testadas na etapa física ou na aplicação. Este projeto apresenta a modelagem, não uma aplicação funcional nem um banco de dados testado.

## 9. Diagrama do projeto

O diagrama completo acompanha este README no repositório, em formato PDF.

## 10. Ferramentas utilizadas

- DBDesigner.net — elaboração do diagrama de banco de dados.
- GitHub — documentação e disponibilização do projeto.
