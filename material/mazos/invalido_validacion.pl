% Este mazo se carga bien, pero errores_mazo/1 debe dar NUEVE errores:
%   copias_invalidas(kyubey, 4)          copias_invalidas(homura, 0)
%   desconocida(sayaka)
%   repetida_en_mazo(mami)               duplicada(madoka)
%   nivel_invalido(walpurgis, 13)        poder_invalido(kyubey, 75)
%   atributo_invalido(homura, tiempo)    mano_no_mostro(contrato)

% Catálogo
mostro(madoka,    8,  luz,       2500).
mostro(madoka,    1,  divino,    9000).
mostro(homura,    7,  tiempo,    2400).
mostro(mami,      7,  luz,       2300).
mostro(kyubey,    1,  luz,       75).
mostro(walpurgis, 13, oscuridad, 4000).
conjuro(contrato).

% Mazo
en_mazo(kyubey, 4).
en_mazo(homura, 0).
en_mazo(sayaka, 2).
en_mazo(mami, 2).
en_mazo(mami, 1).
en_mazo(walpurgis, 1).
en_mazo(contrato, 1).

% Mano
en_mano(madoka).
en_mano(contrato).
