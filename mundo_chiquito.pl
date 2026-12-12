:- ensure_loaded('mazos/mitakihara.pl').

xor(A, B) :- (A, \+ B) ; (\+ A, B).

%compatibles(A,B)
compatibles(A,B) :- mostro(A,X,Y,Z),mostro(B,J,K,L),A\=B,((X == J, Y \= K, Z \= L);(X \= J, Y == K, Z \= L);(X \= J, Y \= K, Z == L)).