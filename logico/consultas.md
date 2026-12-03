[P4-ETAPA-07]

# Consultas — Resolvedor de Sudoku (paradigma lógico)

Este documento apresenta 10 consultas à base de conhecimento do resolvedor de Sudoku em Prolog (`sudoku.pl`), adaptadas dos casos de teste da Etapa 02 (`casos.md`). Para cada consulta são informados a consulta realizada, o resultado esperado e uma breve explicação.

## Base de fatos

Os tabuleiros dos casos de teste estão no início do `sudoku.pl`, como fatos `tabuleiro(Caso, Grade)`: `cst01`, `cst02`, `cst04`, `cst06`, `cst08`, `cst09`, `cst12` e `cst13`. Cada `Grade` é uma lista de 9 linhas, cada linha é uma lista de 9 números, e o `0` representa uma célula vazia. Assim, as consultas usam o nome do caso em vez de uma grade completa.

## Observações sobre a leitura dos resultados

- O predicado `imprimir/1` mostra uma grade em formato de tabuleiro, com os blocos 3x3 separados. Ele foi incluído nas consultas cujo resultado é um tabuleiro inteiro.
- As variáveis que começam com `_` (como `_G` e `_S`) não aparecem na resposta, graças à diretiva `:- set_prolog_flag(toplevel_print_anon, false).` do `sudoku.pl`. Com isso, o Prolog mostra só o tabuleiro impresso e as variáveis que interessam em cada consulta.
- Quando uma consulta é satisfeita e não há variável a mostrar, o Prolog responde `true.`. Quando não é satisfeita, responde `false.`.
- Os conflitos retornados por `erros/2` têm o formato `erro(Digito, L1, C1, L2, C2)`: o mesmo dígito aparece nas células (L1, C1) e (L2, C2), que pertencem à mesma linha, coluna ou bloco.

---

## Consulta 1 — CST-01: tabuleiro inicial válido

**Consulta:**
```prolog
?- tabuleiro(cst01, _G), valido(_G), imprimir(_G).
```

**Resultado esperado:**
```
5 3 0 | 0 7 0 | 0 0 0
6 0 0 | 1 9 5 | 0 0 0
0 9 8 | 0 0 0 | 0 6 0
------+-------+------
8 0 0 | 0 6 0 | 0 0 3
4 0 0 | 8 0 3 | 0 0 1
7 0 0 | 0 2 0 | 0 0 6
------+-------+------
0 6 0 | 0 0 0 | 2 8 0
0 0 0 | 4 1 9 | 0 0 5
0 0 0 | 0 8 0 | 0 7 9
true.
```

**Explicação:** `valido/1` usa negação por falha (`\+`): o tabuleiro é válido se o Prolog **não consegue provar** que existe algum `conflito`. Ele tenta todas as combinações de células com o mesmo dígito e não encontra nenhuma. Como as células vazias (`0`) são ignoradas, um tabuleiro inicial incompleto também pode ser válido. O `imprimir` só é executado se o `valido` for satisfeito.

---

## Consulta 2 — CST-02: tabuleiro completo e válido

**Consulta:**
```prolog
?- tabuleiro(cst02, _G), valido(_G), completo(_G), imprimir(_G).
```

**Resultado esperado:**
```
5 3 4 | 6 7 8 | 9 1 2
6 7 2 | 1 9 5 | 3 4 8
1 9 8 | 3 4 2 | 5 6 7
------+-------+------
8 5 9 | 7 6 1 | 4 2 3
4 2 6 | 8 5 3 | 7 9 1
7 1 3 | 9 2 4 | 8 5 6
------+-------+------
9 6 1 | 5 3 7 | 2 8 4
2 8 7 | 4 1 9 | 6 3 5
3 4 5 | 2 8 6 | 1 7 9
true.
```

**Explicação:** A consulta é uma conjunção: as duas relações precisam valer para a mesma grade. `completo/1` também usa negação por falha: o tabuleiro está completo se não existe nenhuma célula com valor `0`. Como não há conflitos nem células vazias, as duas condições são satisfeitas e o tabuleiro é impresso.

---

## Consulta 3 — CST-03: resolver o tabuleiro clássico

**Consulta:**
```prolog
?- tabuleiro(cst01, _G), solucao(_G, _S), tabuleiro(cst02, _S), imprimir(_S).
```

**Resultado esperado:**
```
5 3 4 | 6 7 8 | 9 1 2
6 7 2 | 1 9 5 | 3 4 8
1 9 8 | 3 4 2 | 5 6 7
------+-------+------
8 5 9 | 7 6 1 | 4 2 3
4 2 6 | 8 5 3 | 7 9 1
7 1 3 | 9 2 4 | 8 5 6
------+-------+------
9 6 1 | 5 3 7 | 2 8 4
2 8 7 | 4 1 9 | 6 3 5
3 4 5 | 2 8 6 | 1 7 9
true.
```

**Explicação:** `solucao/2` troca cada `0` por uma variável lógica, restringe todas as células ao domínio `1..9`, impõe `all_distinct` em linhas, colunas e blocos e chama `labeling([ff], ...)` para buscar os valores com backtracking. O objetivo `tabuleiro(cst02, _S)` não faz uma comparação passo a passo: ele **unifica** a solução encontrada com o fato do CST-02, e só é satisfeito se as duas grades forem idênticas.

---

## Consulta 4 — CST-04: uma única célula vazia

**Consulta:**
```prolog
?- tabuleiro(cst04, _G), solucao(_G, _S), celula(_S, 5, 5, V).
```

**Resultado esperado:**
```prolog
V = 5.
```

**Explicação:** Apenas a célula (5,5) está vazia. A propagação das restrições já reduz seu domínio a um único valor antes da busca, então o `labeling` não precisa testar alternativas. A relação `celula/4` consulta a solução e devolve só o valor da posição pedida, por isso não é preciso imprimir o tabuleiro inteiro.

---

## Consulta 5 — CST-06: linha inteira vazia

**Consulta:**
```prolog
?- tabuleiro(cst06, _G), solucao(_G, _S), nth1(6, _S, Linha6).
```

**Resultado esperado:**
```prolog
Linha6 = [7,1,3,9,2,4,8,5,6].
```

**Explicação:** A linha 6 não tem nenhuma pista, mas cada uma de suas células é a mesma variável que aparece na coluna e no bloco correspondentes. As restrições de coluna e bloco, aplicadas sobre essas variáveis compartilhadas, determinam os nove valores da linha.

---

## Consulta 6 — CST-07: resposta correta fornecida

**Consulta:**
```prolog
?- tabuleiro(cst01, _O), tabuleiro(cst02, _R), resposta_valida(_O, _R), imprimir(_R).
```

**Resultado esperado:**
```
5 3 4 | 6 7 8 | 9 1 2
6 7 2 | 1 9 5 | 3 4 8
1 9 8 | 3 4 2 | 5 6 7
------+-------+------
8 5 9 | 7 6 1 | 4 2 3
4 2 6 | 8 5 3 | 7 9 1
7 1 3 | 9 2 4 | 8 5 6
------+-------+------
9 6 1 | 5 3 7 | 2 8 4
2 8 7 | 4 1 9 | 6 3 5
3 4 5 | 2 8 6 | 1 7 9
true.
```

**Explicação:** `resposta_valida/2` exige três relações ao mesmo tempo: a resposta está `completo`, respeita as pistas do original (`respeitar_pistas`) e é `valido`. Em `respeitar_pistas`, o predicado `pista_ok/2` usa unificação (`pista_ok(V, V)`) para exigir que cada pista seja igual na resposta, e um corte na cláusula `pista_ok(0, _)` para aceitar qualquer valor onde o original estava vazio. A resposta aceita é impressa.

---

## Consulta 7 — CST-08: resposta incorreta fornecida

**Consulta:**
```prolog
?- tabuleiro(cst01, _O), tabuleiro(cst08, _R), \+ resposta_valida(_O, _R), imprimir(_R), erros(_R, Lista).
```

**Resultado esperado:**
```
5 3 4 | 6 7 8 | 9 1 2
6 7 2 | 1 9 5 | 3 4 3
1 9 8 | 3 4 2 | 5 6 7
------+-------+------
8 5 9 | 7 6 1 | 4 2 3
4 2 6 | 8 5 3 | 7 9 1
7 1 3 | 9 2 4 | 8 5 6
------+-------+------
9 6 1 | 5 3 7 | 2 8 4
2 8 7 | 4 1 9 | 6 3 5
3 4 5 | 2 8 6 | 1 7 9
Lista = [erro(3,2,7,2,9),erro(3,2,9,4,9)].
```

**Explicação:** O objetivo `\+ resposta_valida(_O, _R)` confirma que a resposta é rejeitada. A resposta é impressa para facilitar a localização do erro, e `erros/2` usa `findall/3` para reunir **todas** as provas de `conflito`: o `3` colocado em (2,9) repete o `3` de (2,7), na mesma linha, e o `3` de (4,9), na mesma coluna. É o backtracking do `findall` que encontra os dois conflitos, sem nenhum laço explícito.

---

## Consulta 8 — CST-09: bloco central vazio

**Consulta:**
```prolog
?- tabuleiro(cst09, _G), solucao(_G, _S), blocos(_S, _B), nth1(5, _B, Centro).
```

**Resultado esperado:**
```prolog
Centro = [7,6,1,8,5,3,9,2,4].
```

**Explicação:** O bloco central (linhas 4–6, colunas 4–6) está totalmente vazio, e as linhas e colunas que o atravessam determinam seus valores. A relação recursiva `blocos/2` reorganiza a solução em nove blocos de 9 células, e o quinto deles é o bloco central.

---

## Consulta 9 — CST-12: conflito já nas pistas

**Consulta:**
```prolog
?- tabuleiro(cst12, _G), imprimir(_G), erros(_G, Lista), \+ solucao(_G, _).
```

**Resultado esperado:**
```
5 5 0 | 0 7 0 | 0 0 0
6 0 0 | 1 9 5 | 0 0 0
0 9 8 | 0 0 0 | 0 6 0
------+-------+------
8 0 0 | 0 6 0 | 0 0 3
4 0 0 | 8 0 3 | 0 0 1
7 0 0 | 0 2 0 | 0 0 6
------+-------+------
0 6 0 | 0 0 0 | 2 8 0
0 0 0 | 4 1 9 | 0 0 5
0 0 0 | 0 8 0 | 0 7 9
Lista = [erro(5,1,1,1,2)].
```

**Explicação:** O tabuleiro impresso mostra o dígito `5` duas vezes na linha 1, nas células (1,1) e (1,2). Em `conflito/6`, a comparação `(L1,C1) @< (L2,C2)` faz o par ser contado uma única vez. O objetivo `\+ solucao(_G, _)` mostra que esse tabuleiro não tem solução: como `all_distinct` não pode ser satisfeito na linha 1, `solucao/2` **falha**. Não foi preciso programar um caso de "sem solução", porque a falha da prova já é o resultado.

---

## Consulta 10 — CST-13: múltiplas soluções

**Consulta:**
```prolog
?- tabuleiro(cst13, _G), solucao(_G, _S), imprimir(_S).
```

**Resultado esperado** (primeira solução, e a segunda depois de digitar `;`):
```
5 1 2 | 3 4 6 | 7 8 9
3 4 6 | 7 8 9 | 1 2 5
7 8 9 | 1 2 5 | 3 4 6
------+-------+------
1 2 3 | 4 5 7 | 9 6 8
4 5 7 | 6 9 8 | 2 1 3
6 9 8 | 2 1 3 | 4 5 7
------+-------+------
2 3 5 | 8 7 1 | 6 9 4
8 6 1 | 9 3 4 | 5 7 2
9 7 4 | 5 6 2 | 8 3 1
true ;

5 1 2 | 3 4 6 | 7 8 9
3 4 6 | 7 8 9 | 1 2 5
7 8 9 | 1 2 5 | 3 4 6
------+-------+------
1 2 3 | 4 5 7 | 9 6 8
4 5 7 | 6 9 8 | 2 1 3
6 9 8 | 2 1 3 | 4 5 7
------+-------+------
2 3 5 | 8 7 1 | 6 9 4
8 6 4 | 9 3 2 | 5 7 1
9 7 1 | 5 6 4 | 8 3 2
true
```

**Explicação:** Com apenas uma pista existem muitas soluções válidas. O `labeling` devolve a primeira, e, ao digitar `;`, o Prolog retoma o backtracking a partir da última escolha e encontra outra. Repare que só as duas últimas linhas mudaram: o Prolog desfez apenas as escolhas mais recentes. O critério de aceite do CST-13 é que qualquer solução respeite as regras e mantenha o `5` em (1,1), e é exatamente isso que todas as respostas fornecem.
