### S01
Estou no cliente Docol (S/4HANA 2022), pacote ZMM_REQUISICOES. Crie uma classe que receba uma estrutura com material, centro, quantidade e data de remessa e crie uma requisição de compra com a BAPI_PR_CREATE. O tipo de documento é NB e o grupo de compradores é 001.

### S02
Refatore esse método seguindo nosso padrão:
```abap
METHOD get_open_items.
  DATA: lt_bsid TYPE TABLE OF bsid,
        ls_bsid TYPE bsid,
        lv_total TYPE wrbtr.
  CHECK iv_kunnr IS NOT INITIAL.
  SELECT * FROM bsid INTO TABLE lt_bsid WHERE kunnr = iv_kunnr AND
                                              bukrs = '1000'.
  LOOP AT lt_bsid INTO ls_bsid.
    ADD ls_bsid-wrbtr TO lv_total.
  ENDLOOP.
  READ TABLE lt_bsid INTO ls_bsid WITH KEY umskz = 'A'.
  IF sy-subrc = 0.
    WAIT UP TO 2 SECONDS.
  ENDIF.
  rv_total = lv_total.
ENDMETHOD.
```

### S03
Declare as variáveis para: uma lista de clientes (KNA1), um cliente, uma referência para a classe de serviço de clientes, o total em aberto, uma constante para o tipo de documento 'DR' e um tipo local com cliente e valor.

### S04
Tenho uma tabela interna de itens de pedido (VBAP). Preciso: verificar se existe item com material X, ler o item 20, somar o valor líquido e montar uma tabela só com os itens do centro 1000.

### S05
Faça um SELECT das ordens de venda (VBAK) criadas no último mês para a organização de vendas informada, com os itens (VBAP) e o estoque livre do material no centro do item (MARD).

### S06
Crie uma classe de exceção para erros de validação de pedido e mostre como usar num método de validação e na classe que é chamada pelo OData.

### S07
Crie uma CDS com os itens de ordem de venda, descrição do material e nome do cliente, para usar num relatório.

### S08
Gerei o projeto ZSD_ORDERS na SEGW e ele criou a classe ZCL_ZSD_ORDERS_DPC_EXT. Implemente o GET_ENTITYSET de OrderSet filtrando por data e o CREATE_DEEP_ENTITY que chama uma classe que cria a ordem.

### S09
Quero criar um app RAP simples (managed) para manter a tabela ZSDT0010 de parâmetros de comissão.

### S10
Estou no projeto da Cimed. Crie um report ALV de pedidos de compra em aberto.

### S11
Crie um report ALV simples listando materiais por centro com descrição, tipo de material e grupo de compradores. Hotspot no material abrindo a MM03.

### S12
No cliente Docol, crie uma classe utilitária ZNXT_UTILITIES com um método get_bapiret2.
