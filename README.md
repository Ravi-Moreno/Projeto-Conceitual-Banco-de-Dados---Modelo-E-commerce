# Projeto Conceitual de Banco de Dados — E-commerce

## Sobre o projeto

Este projeto foi desenvolvido como parte do desafio de modelagem de banco de dados para um cenário de e-commerce.

O objetivo foi construir um modelo de dados capaz de representar as principais operações de uma plataforma de vendas online, considerando clientes, pedidos, produtos, fornecedores, estoque, pagamentos e entregas.

## Contexto

A plataforma permite o cadastro de clientes pessoa física ou jurídica, que podem realizar múltiplos pedidos e possuir diferentes endereços.

Cada pedido pode conter um ou mais produtos. Os produtos são fornecidos por fornecedores e possuem controle de estoque.

O modelo também contempla informações relacionadas ao pagamento dos pedidos e ao processo de entrega, incluindo status e código de rastreio.

## Principais entidades

- Cliente
- Pessoa Física
- Pessoa Jurídica
- Endereço
- Pedido
- Item do Pedido
- Produto
- Fornecedor
- Estoque
- Produto Estoque
- Pagamento
- Entrega

## Regras de negócio consideradas

Um cliente pode realizar vários pedidos e possuir vários endereços.

Cada produto possui um fornecedor.

Um pedido deve possuir um ou mais produtos, sendo a relação entre pedidos e produtos representada pela entidade Item_Pedido.

Os produtos podem estar armazenados em diferentes estoques, sendo a quantidade controlada pela entidade Produto_Estoque.

Um pedido pode possuir registros de pagamento e possui informações relacionadas à sua entrega.

## Modelo do banco de dados

O diagrama completo do projeto está disponível no arquivo:

`modelo-ecommerce.pdf`

## Ferramenta utilizada

O modelo foi desenvolvido utilizando o DBDesigner.net.
