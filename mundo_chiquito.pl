:- ensure_loaded('mazos/mitakihara.pl').

%compatibles(A,B)
compatibles(A,B) :- mostro(A,X,Y,Z),mostro(B,J,K,L),A\=B,((X == J, Y \= K, Z \= L);(X \= J, Y == K, Z \= L);(X \= J, Y \= K, Z == L)).


terna(M,P,B) :- en_mano(M),en_mazo(P,_),compatibles(M,P),en_mazo(B,_),compatibles(P,B).