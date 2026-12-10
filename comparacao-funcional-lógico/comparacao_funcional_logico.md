# Comparação entre as implementações funcional e lógica

Este documento compara as duas últimas versões do resolvedor de Sudoku: a funcional, implementada em Haskell (`Sudoku.hs`, Etapa 06), e a lógica, implementada em Prolog (`sudoku.pl`, Etapa 07). As duas resolvem o mesmo problema e atendem aos mesmos casos de teste, mas foram construídas a partir de formas de pensar bastante diferentes. O objetivo é mostrar, com exemplos do próprio código, onde essas diferenças aparecem.

## 1. Representação

Nas duas versões, o tabuleiro é representado da mesma forma: uma lista de 9 linhas, cada uma com 9 números, em que o 0 indica uma célula vazia. A diferença está no que é construído em torno desse dado.

Em Haskell, foram definidos tipos para dar nome a cada parte do problema: `Tabuleiro` (`[[Int]]`), `Posicao` (`(Int, Int)`), `Erro` (um dígito e duas posições) e `Mascaras` (os bitmasks de linhas, colunas e blocos). O problema é representado por dados e pelas funções que operam sobre eles. A função `valorEm`, por exemplo, recebe um tabuleiro e uma posição e devolve o valor armazenado ali.

Em Prolog, não há declaração de tipos. O problema é representado por fatos e relações. Os tabuleiros dos casos de teste foram armazenados como fatos, como `tabuleiro(cst01, Grade)`, e o acesso a uma célula passou a ser a relação `celula(Grade, L, C, V)`. Essa relação não possui entrada nem saída fixas: quando L e C são informados, ela retorna V; quando L e C ficam livres, ela lista todas as células da grade. Em Haskell, cada um desses usos exige uma função própria (`valorEm` e a lista `posicoes`).

Outra diferença está nas colunas e nos blocos. Em Haskell, eles não existem como dado e são calculados quando necessário, por meio da função `indiceBloco`. Em Prolog, os predicados `colunas` e `blocos` reorganizam a grade em listas de colunas e de blocos. Como essas listas contêm as mesmas variáveis da grade, a célula da linha, a da coluna e a do bloco são exatamente a mesma variável. Foi isso que permitiu escrever a resolução apenas com restrições.

## 2. Controle

Este é o ponto em que a diferença entre os dois paradigmas fica mais evidente.

Em Haskell, o controle do processo é do programador. Cada transformação e a ordem em que elas acontecem foram definidas explicitamente: `mascarasIniciais` transforma o tabuleiro em máscaras, `escolherCelula` seleciona a célula com menos candidatos (MRV), `digitosDe` converte um bitmask em uma lista de dígitos e `buscar` tenta cada um deles. A validação segue a mesma lógica: `validar` aplica `errosDoDigito` aos dígitos de 1 a 9, que filtra as posições, gera os pares com `paresDe` e mantém apenas os que estão em conflito. O resultado é uma cadeia de transformações montada passo a passo.

Em Prolog, o programa apenas descreve o que precisa ser verdadeiro, e o mecanismo de inferência decide como provar. A regra `solucao` declara que as células estão entre 1 e 9 e que não há repetição em linhas, colunas e blocos:

```prolog
solucao(Grade, Solucao) :-
    maplist(linha_varlog, Grade, Solucao),
    append(Solucao, Celulas),
    Celulas ins 1..9,
    maplist(all_distinct, Solucao),
    colunas(Solucao, Colunas),
    maplist(all_distinct, Colunas),
    blocos(Solucao, Blocos),
    maplist(all_distinct, Blocos),
    labeling([ff], Celulas).
```

Em nenhum momento o código indica qual célula escolher, qual valor tentar ou quando voltar atrás. A validação também mudou de forma: em vez de gerar uma lista de erros e verificar se ela está vazia, a regra `valido` afirma que a grade é válida se não for possível provar a existência de um `conflito`. A busca pelos conflitos é feita pelo próprio Prolog.

Em resumo, em Haskell o código descreve “como” resolver; em Prolog, descreve “o que” deve ser verdadeiro, e o controle fica com a linguagem.

## 3. Busca

Em Haskell, a busca foi programada explicitamente. A função `buscar` escolhe a célula mais restrita, monta a lista de candidatos e tenta cada um com `listToMaybe (mapMaybe tentar candidatos)`. Cada tentativa recebe um tabuleiro novo, então, quando falha, apenas devolve `Nothing` e é descartada. A avaliação preguiçosa cumpre o papel de “parar na primeira solução”: depois que uma tentativa dá certo, as seguintes não chegam a ser avaliadas. A abordagem funciona bem, mas toda a estratégia (MRV, bitmask e ordem das tentativas) precisou ser escrita manualmente.

Em Prolog, a busca já faz parte da linguagem e aparece em dois níveis:

- a busca padrão do Prolog, por backtracking. É ela que faz o `conflito` percorrer as combinações de células e que permite ao `findall` do predicado `erros` reunir todos os conflitos, sem nenhum laço;
- a busca por restrições da biblioteca clpfd. O `all_distinct` elimina valores impossíveis antes de qualquer tentativa, e o `labeling([ff], ...)` completa o trabalho. A opção `ff` (first fail) escolhe primeiro a variável com menos valores possíveis, que é a mesma heurística MRV implementada manualmente nas versões em C e em Haskell.

Na prática, a diferença é grande: em Haskell, a busca ocupa várias funções e depende das máscaras para obter os candidatos; em Prolog, ela se resume a uma linha.

## 4. Recursão

Nenhuma das duas linguagens possui laços, por isso a recursão está presente nas duas, mas de formas diferentes.

Em Haskell, a recursão explícita mais importante é a da função `buscar`, que chama a si mesma a cada tentativa até não restar nenhuma célula vazia. No restante do código, ela fica escondida nas funções de alta ordem: `map`, `filter`, `concatMap`, `zipWith` e `foldl'` percorrem as listas sem que a recursão precise ser escrita. Na montagem das máscaras, por exemplo, foi utilizado `foldl' marcar mascaraVazia pistas` em vez de uma função recursiva própria.

Em Prolog, a recursão aparece na definição das relações sobre listas. O melhor exemplo é o `blocos_de_3_linhas`, que retira três células de cada uma das três linhas, forma um bloco e chama a si mesmo com o restante das linhas:

```prolog
blocos_de_3_linhas([], [], [], []).
blocos_de_3_linhas([A1,A2,A3|R1], [B1,B2,B3|R2], [C1,C2,C3|R3],
                   [[A1,A2,A3,B1,B2,B3,C1,C2,C3] | Resto]) :-
    blocos_de_3_linhas(R1, R2, R3, Resto).
```

Nesse caso, a recursão vem acompanhada da unificação: a própria cabeça da cláusula separa as células, sem uso de índices. Por outro lado, a resolução não contém nenhuma recursão escrita no código. Ela existe, mas fica dentro do `labeling`. Em Haskell acontece o oposto: a recursão principal está justamente na busca.

## 5. Determinismo

Na versão funcional, toda a solução é determinística. Cada função devolve sempre o mesmo resultado para a mesma entrada, e `resolver` tem o tipo `Tabuleiro -> Maybe Tabuleiro`: ou devolve uma solução, ou devolve `Nothing`. No caso CST-13, que possui apenas uma pista e muitas soluções possíveis, a versão em Haskell sempre retorna a mesma solução, e não há como obter outra sem alterar o código (por exemplo, substituindo `listToMaybe` por algo que devolva a lista completa).

Na versão lógica, algumas partes são determinísticas e outras podem produzir várias respostas:

- Determinísticas: `colunas`, `blocos`, `valido`, `completo`, `erros` e `resposta_valida`, que sempre produzem uma única resposta ou falham. Em `mesma_unidade`, `pista_ok` e `varlog`, isso é garantido pelo corte (`!`): sem ele, duas células na mesma linha e no mesmo bloco seriam contadas duas vezes, e `pista_ok(0, 0)` teria duas respostas.
- Com múltiplas soluções: `celula` com L e C livres (uma resposta para cada célula), `conflito` (uma resposta para cada par em conflito) e `solucao`. No CST-13, cada `;` digitado no terminal faz o Prolog voltar à última escolha do `labeling` e apresentar outra solução válida, sempre com o 5 na célula (1,1).

Esse não determinismo permite consultas que, em Haskell, exigiriam funções separadas, mas também pede cuidado. Sem os cortes, algumas consultas retornariam respostas repetidas.

## 6. Legibilidade

Cada implementação expressa melhor uma parte diferente do problema.

As regras do Sudoku ficaram mais claras em Prolog. A regra `solucao` é praticamente uma tradução direta das regras do jogo: números de 1 a 9, sem repetição na linha, na coluna e no bloco. Não é necessário entender bitmask nem MRV para saber o que o programa resolve. O mesmo vale para `resposta_valida`, que afirma literalmente que a resposta está completa, respeita as pistas e é válida.

Já o processo de resolução, ou seja, o algoritmo em si, fica mais legível em Haskell. A leitura de `buscar`, `escolherCelula` e `candidatos` permite acompanhar cada passo, e os tipos das funções deixam claro o que entra e o que sai. Em Prolog, o algoritmo está dentro do `labeling`: o leitor sabe o que é resolvido, mas não vê como.

Algumas partes do código em Prolog também exigem bom conhecimento da linguagem para serem compreendidas, como o corte em `mesma_unidade`, a negação por falha em `valido` e a possibilidade de usar uma regra nos dois sentidos. Boa parte dos erros durante o desenvolvimento veio justamente desses pontos, como tentar usar o resultado de um `append` como se fosse o retorno de uma função.

## 7. Manutenção

Para alterar as regras do jogo, a versão em Prolog é mais simples. Para incluir a variante em que as diagonais também não podem repetir números, bastaria criar um predicado que monte as duas diagonais e acrescentar mais um `maplist(all_distinct, Diagonais)` à regra `solucao`. Em Haskell, a mesma mudança afetaria as máscaras (com uma quarta lista), além das funções `marcar`, `candidatos` e `mesmaUnidade`.

Para alterar o algoritmo, a versão em Haskell oferece mais liberdade. Trocar a heurística de escolha da célula exige apenas reescrever `escolherCelula`; os tipos mostram o que cada função recebe e devolve, e o compilador aponta qualquer ponto que tenha ficado inconsistente. Em Prolog, os ajustes na busca se limitam às opções oferecidas pelo `labeling`, e erros como um argumento na posição errada só aparecem na execução. Foi o que ocorreu quando `valido` foi escrito com `_` no lugar de `Grade`: o arquivo carregou normalmente, e o erro só apareceu ao executar a consulta.

O tamanho do tabuleiro também deve ser considerado. A versão em Haskell depende do formato 9x9 em vários pontos (`[0 .. 8]`, `0x1FF` e `[1 .. 9]`). Na versão em Prolog, seria necessário alterar o `ins 1..9` e o predicado `blocos` (que agrupa de três em três), mas as demais regras continuariam as mesmas.

## 8. Expressividade

### Situações em que a programação funcional foi mais expressiva

- Composição de transformações: toda a validação é `concatMap (errosDoDigito tab) [1 .. 9]`, e cada etapa (filtrar, gerar pares e manter conflitos) é uma função pequena.
- Estado sem mutação: cada tentativa recebe um tabuleiro novo por meio de `definirValor`, o que elimina a etapa de desfazer alterações que existia em C.
- Separação entre cálculo e entrada/saída: os relatórios são funções puras que devolvem texto, e apenas `main`, `executar` e as funções de leitura interagem com o terminal e com arquivos.
- Controle detalhado do algoritmo: bitmask, MRV e a parada na primeira solução ficaram explícitos e sob controle do programador.

### Situações em que a programação lógica foi mais expressiva

- Descrição das regras: a resolução é apenas a lista de restrições do Sudoku, sem nenhum algoritmo escrito manualmente.
- Relações reversíveis: a mesma regra `solucao` resolve um tabuleiro e também verifica uma resposta pronta. No CST-08, a consulta `solucao(Original, RespostaErrada)` simplesmente retorna `false`.
- Obtenção de todas as respostas: o `findall` em `erros` e o `;` no CST-13 fornecem todas as soluções sem código adicional.
- Unificação: em `pista_ok(V, V)` e em `mesma_unidade(_, C, _, C)`, repetir a variável na cabeça da cláusula já exige que os valores sejam iguais.
- Ausência de solução: no CST-12, não foi necessário tratar o caso “sem solução”, pois a própria falha da prova já é a resposta.

## 9. Conclusão

Não é possível afirmar que um paradigma seja melhor que o outro neste projeto. Cada um apresentou vantagens em situações diferentes.

A programação lógica foi mais vantajosa quando o objetivo era descrever o problema. As regras do Sudoku são restrições, e o Prolog trabalha diretamente com restrições. Com isso, a resolução, a validação e a verificação de respostas ficaram mais curtas, mais fáceis de ler e mais simples de estender com novas regras. Também foi a única versão em que foi possível listar várias soluções e usar a mesma regra tanto para resolver quanto para verificar.

A desvantagem é a perda de controle sobre o processo. O desempenho e a estratégia de busca dependem do `labeling` e da biblioteca clpfd, e vários erros que em Haskell seriam detectados pelo compilador só aparecem em Prolog no momento da consulta. O corte e a negação por falha também exigem atenção, já que, usados no lugar errado, alteram o resultado sem nenhum aviso.

A programação funcional foi mais vantajosa quando o objetivo era controlar como o problema é resolvido. O algoritmo ficou explícito, previsível e verificado pelos tipos, e a ausência de mutação tornou o backtracking mais simples do que na versão em C. A desvantagem é a quantidade de código necessária para chegar ao mesmo resultado: máscaras, heurística, escolha da célula e a recursão da busca precisaram ser escritas, enquanto em Prolog bastou declarar as regras.

Na prática, para um resolvedor com desempenho previsível ou com uma estratégia de busca específica, o paradigma funcional é a escolha mais adequada. Para experimentar variações de regras, verificar respostas ou explorar todas as soluções possíveis, o paradigma lógico se mostra mais apropriado.
