:- encoding(utf8).
% Declara a codificação UTF-8 para que os acentos dos comentários sejam lidos corretamente.

% Biblioteca de restrições sobre inteiros: ins, all_distinct, labeling e transpose.
:- use_module(library(clpfd)).
% Mostra as listas inteiras nas respostas, sem abreviar com |...
:- set_prolog_flag(answer_write_options, [max_depth(0)]).
% Não exibe, na resposta, as variáveis cujo nome começa com _ (ex.: _G, _S).
:- set_prolog_flag(toplevel_print_anon, false).



% Fatos tabuleiro(Caso, Grade): cada grade tem 9 linhas de 9 números,
% e o 0 representa uma célula vazia.
% [FATOS] Cada tabuleiro é uma afirmação incondicional da base de conhecimento.
% Uma consulta como tabuleiro(cst01, G) unifica G com a grade guardada no fato.
tabuleiro(cst01, [[5,3,0,0,7,0,0,0,0],
                  [6,0,0,1,9,5,0,0,0],
                  [0,9,8,0,0,0,0,6,0],
                  [8,0,0,0,6,0,0,0,3],
                  [4,0,0,8,0,3,0,0,1],
                  [7,0,0,0,2,0,0,0,6],
                  [0,6,0,0,0,0,2,8,0],
                  [0,0,0,4,1,9,0,0,5],
                  [0,0,0,0,8,0,0,7,9]]).

tabuleiro(cst02, [[5,3,4,6,7,8,9,1,2],
                  [6,7,2,1,9,5,3,4,8],
                  [1,9,8,3,4,2,5,6,7],
                  [8,5,9,7,6,1,4,2,3],
                  [4,2,6,8,5,3,7,9,1],
                  [7,1,3,9,2,4,8,5,6],
                  [9,6,1,5,3,7,2,8,4],
                  [2,8,7,4,1,9,6,3,5],
                  [3,4,5,2,8,6,1,7,9]]).

tabuleiro(cst04, [[5,3,4,6,7,8,9,1,2],
                  [6,7,2,1,9,5,3,4,8],
                  [1,9,8,3,4,2,5,6,7],
                  [8,5,9,7,6,1,4,2,3],
                  [4,2,6,8,0,3,7,9,1],
                  [7,1,3,9,2,4,8,5,6],
                  [9,6,1,5,3,7,2,8,4],
                  [2,8,7,4,1,9,6,3,5],
                  [3,4,5,2,8,6,1,7,9]]).

tabuleiro(cst06, [[5,3,4,6,7,8,9,1,2],
                  [6,7,2,1,9,5,3,4,8],
                  [1,9,8,3,4,2,5,6,7],
                  [8,5,9,7,6,1,4,2,3],
                  [4,2,6,8,5,3,7,9,1],
                  [0,0,0,0,0,0,0,0,0],
                  [9,6,1,5,3,7,2,8,4],
                  [2,8,7,4,1,9,6,3,5],
                  [3,4,5,2,8,6,1,7,9]]).

tabuleiro(cst08, [[5,3,4,6,7,8,9,1,2],
                  [6,7,2,1,9,5,3,4,3],
                  [1,9,8,3,4,2,5,6,7],
                  [8,5,9,7,6,1,4,2,3],
                  [4,2,6,8,5,3,7,9,1],
                  [7,1,3,9,2,4,8,5,6],
                  [9,6,1,5,3,7,2,8,4],
                  [2,8,7,4,1,9,6,3,5],
                  [3,4,5,2,8,6,1,7,9]]).

tabuleiro(cst09, [[5,3,4,6,7,8,9,1,2],
                  [6,7,2,1,9,5,3,4,8],
                  [1,9,8,3,4,2,5,6,7],
                  [8,5,9,0,0,0,4,2,3],
                  [4,2,6,0,0,0,7,9,1],
                  [7,1,3,0,0,0,8,5,6],
                  [9,6,1,5,3,7,2,8,4],
                  [2,8,7,4,1,9,6,3,5],
                  [3,4,5,2,8,6,1,7,9]]).

tabuleiro(cst12, [[5,5,0,0,7,0,0,0,0],
                  [6,0,0,1,9,5,0,0,0],
                  [0,9,8,0,0,0,0,6,0],
                  [8,0,0,0,6,0,0,0,3],
                  [4,0,0,8,0,3,0,0,1],
                  [7,0,0,0,2,0,0,0,6],
                  [0,6,0,0,0,0,2,8,0],
                  [0,0,0,4,1,9,0,0,5],
                  [0,0,0,0,8,0,0,7,9]]).

tabuleiro(cst13, [[5,0,0,0,0,0,0,0,0],
                  [0,0,0,0,0,0,0,0,0],
                  [0,0,0,0,0,0,0,0,0],
                  [0,0,0,0,0,0,0,0,0],
                  [0,0,0,0,0,0,0,0,0],
                  [0,0,0,0,0,0,0,0,0],
                  [0,0,0,0,0,0,0,0,0],
                  [0,0,0,0,0,0,0,0,0],
                  [0,0,0,0,0,0,0,0,0]]).




% Relaciona a grade, a linha L, a coluna C e o valor V da célula.
% Funciona nos dois sentidos: com L e C livres, enumera todas as células.
% [RELAÇÃO / VARIÁVEIS LÓGICAS] Não há entrada nem saída fixas: o argumento
% que estiver livre é preenchido. Com L e C livres, o nth1 deixa pontos de
% escolha, e o backtracking devolve uma célula diferente a cada nova tentativa.
celula(Grade, L, C, V) :-
    nth1(L, Grade, Linha),
    nth1(C, Linha, V).

% As colunas da grade são as linhas da sua matriz transposta.
colunas(Grade, Colunas) :-
    transpose(Grade, Colunas).

% Recebe três linhas e forma os blocos 3x3 dessa faixa, tirando
% três células de cada linha por vez, de forma recursiva.
% [UNIFICAÇÃO] A cabeça [A1,A2,A3|R1] só casa com uma linha de pelo menos
% 3 elementos e já separa as células, sem acesso por índice.
% [RECURSÃO] A cláusula chama a si mesma com o restante das linhas (R1, R2, R3);
% o caso base, com as três listas vazias, encerra a recursão.
blocos_de_3_linhas([], [], [], []).
blocos_de_3_linhas([A1,A2,A3|R1], [B1,B2,B3|R2], [C1,C2,C3|R3],
                   [[A1,A2,A3,B1,B2,B3,C1,C2,C3] | Resto]) :-
    blocos_de_3_linhas(R1, R2, R3, Resto).

% Divide a grade em faixas de 3 linhas e junta os blocos de todas
% as faixas, resultando nos 9 blocos 3x3 do tabuleiro.
% [RECURSÃO] Cada chamada consome 3 linhas e resolve o restante recursivamente;
% a grade vazia é o caso base. Como só reorganiza a lista, funciona com variáveis.
blocos([], []).
blocos([L1,L2,L3|Resto], X) :-
    blocos_de_3_linhas(L1, L2, L3, BlocosFaixa),
    blocos(Resto, BlocosResto),
    append(BlocosFaixa, BlocosResto, X).



% Verdadeiro se as células (L1,C1) e (L2,C2) estão na mesma coluna,
% na mesma linha ou no mesmo bloco 3x3; o corte evita respostas repetidas.
% [UNIFICAÇÃO] Repetir a variável C (ou L) na cabeça exige que os dois
% argumentos sejam iguais, sem nenhuma comparação explícita no corpo.
% [CORTE] Duas células na mesma linha e no mesmo bloco satisfariam duas cláusulas;
% o ! descarta as demais, e o mesmo conflito não é contado duas vezes.
mesma_unidade(_, C, _, C) :- !.
mesma_unidade(L, _, L, _) :- !.
mesma_unidade(L1, C1, L2, C2) :-
    X is (L1-1)//3 * 3 + (C1-1)//3,
    Y is (L2-1)//3 * 3 + (C2-1)//3,
    X =:= Y, !.

% Há conflito quando o mesmo dígito D (diferente de 0) aparece em duas
% células da mesma unidade; o @< faz cada par ser contado uma só vez.
% [BUSCA / BACKTRACKING] Não há laços: o primeiro celula escolhe uma célula e
% o segundo procura outra com o mesmo D. Se um teste falha, o Prolog volta à
% última escolha e tenta a próxima célula, até percorrer todas as combinações.
conflito(Grade, D, L1, C1, L2, C2) :-
    celula(Grade, L1, C1, D), D > 0,
    celula(Grade, L2, C2, D),
    (L1,C1) @< (L2,C2),
    mesma_unidade(L1, C1, L2, C2).

% Negação por falha: a grade é válida se não é possível provar
% a existência de nenhum conflito.
% [NEGAÇÃO POR FALHA] O \+ tenta provar conflito; se toda a busca falha, \+ é
% verdadeiro. "Não há erro" vira "não consegui provar que há erro".
valido(Grade) :- \+ conflito(Grade, _, _, _, _, _).

% Reúne em uma lista todos os conflitos da grade, no formato
% erro(Digito, L1, C1, L2, C2).
% [BACKTRACKING] O findall força o Prolog a voltar depois de cada prova
% de conflito e buscar a próxima, guardando todas as respostas encontradas.
erros(Grade, Lista) :-
    findall(erro(D,L1,C1,L2,C2), conflito(Grade, D, L1, C1, L2, C2), Lista).



% Negação por falha: a grade está completa se não existe
% nenhuma célula com valor 0.
% [NEGAÇÃO POR FALHA] celula(Grade, _, _, 0) busca uma célula vazia em toda
% a grade; se a busca falha, o \+ conclui que a grade está completa.
completo(Grade) :- \+ celula(Grade, _, _, 0).

% Compara uma célula do original com a da resposta: se o original
% está vazio (0), aceita qualquer valor; senão, os dois devem ser iguais.
% [UNIFICAÇÃO] pista_ok(V, V) só é satisfeito se os dois valores unificam.
% [CORTE] Com o original 0, o ! impede a segunda cláusula de gerar outra resposta.
pista_ok(0, _) :- !.
pista_ok(V, V).

% A resposta respeita as pistas se cada célula preenchida do original
% tem o mesmo valor na resposta (compara as grades achatadas).
respeitar_pistas(Original, Resposta) :-
    append(Original, ListaOriginal),
    append(Resposta, ListaResposta),
    maplist(pista_ok, ListaOriginal, ListaResposta).

% Uma resposta é válida se está completa, respeita as pistas
% do tabuleiro original e não possui conflitos.
% [REGRA] A validade é definida como a conjunção de três relações que precisam
% ser verdadeiras ao mesmo tempo; se qualquer uma falhar, a consulta falha.
resposta_valida(Original, Resposta) :-
    completo(Resposta),
    respeitar_pistas(Original, Resposta),
    valido(Resposta).




% Troca uma célula vazia (0) por uma variável lógica livre;
% uma pista continua com o mesmo valor.
% [VARIÁVEIS LÓGICAS] O _ é uma incógnita sem valor, que as restrições e o
% labeling vão determinar. [CORTE] O ! impede que o 0 caia também em varlog(V, V).
varlog(0, _) :- !.
varlog(V, V).

% Aplica varlog a cada célula de uma linha.
linha_varlog(LinhaOriginal, LinhaNova) :-
    maplist(varlog, LinhaOriginal, LinhaNova).

% Resolve o tabuleiro: as células vazias viram variáveis com domínio 1..9,
% sem repetição em linhas, colunas e blocos; o labeling busca os valores.
% [RELAÇÃO] O programa só descreve o que uma solução precisa satisfazer. A mesma
% variável está na linha, na coluna e no bloco, e restringi-la num lugar afeta os outros.
% [BUSCA / BACKTRACKING] O labeling([ff], ...) atribui valores começando pela
% célula com menos candidatos; se surge contradição, volta e tenta o próximo valor.
% Se nenhuma atribuição satisfaz as restrições, a consulta falha (sem solução).
% Com Solucao já preenchida, a mesma regra apenas verifica se ela é válida.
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



% Imprime a grade linha a linha, com um separador horizontal
% depois das linhas 3 e 6 para destacar os blocos 3x3.
imprimir(Grade) :-
    nl,
    forall(nth1(L, Grade, Linha),
           ( imprimir_linha(Linha),
             (  (L =:= 3 ; L =:= 6) -> writeln('------+-------+------') ; true ) )).

% Imprime os 9 valores de uma linha, separando os blocos com |.
% [UNIFICAÇÃO] A cabeça [A,B,...,I] separa os 9 valores da linha de uma só vez.
imprimir_linha([A,B,C,D,E,F,G,H,I]) :-
    format("~w ~w ~w | ~w ~w ~w | ~w ~w ~w~n", [A,B,C,D,E,F,G,H,I]).