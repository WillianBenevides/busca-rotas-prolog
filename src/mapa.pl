% Mapa do estado do Rio de Janeiro (grafo nao direcionado e ponderado).
% cidade(Nome, Latitude, Longitude) e estrada(CidadeA, CidadeB, Km).
% Cada estrada aparece uma vez; a volta e dada por vizinho/3 (busca.pl).

:- module(mapa, [cidade/3, estrada/3]).

% Regiao Metropolitana
cidade(rio_de_janeiro,         -22.9068, -43.1729).
cidade(niteroi,                -22.8833, -43.1036).
cidade(sao_goncalo,            -22.8268, -43.0539).
cidade(duque_de_caxias,        -22.7858, -43.3117).
cidade(nova_iguacu,            -22.7592, -43.4511).
cidade(itaguai,                -22.8522, -43.7753).
cidade(mage,                   -22.6556, -43.0403).
cidade(itaborai,               -22.7444, -42.8597).
cidade(marica,                 -22.9194, -42.8186).

% Regiao Serrana
cidade(petropolis,             -22.5050, -43.1786).
cidade(teresopolis,            -22.4125, -42.9664).
cidade(nova_friburgo,          -22.2819, -42.5311).
cidade(cachoeiras_de_macacu,   -22.4628, -42.6528).
cidade(cantagalo,              -21.9819, -42.3678).
cidade(tres_rios,              -22.1165, -43.2092).

% Baixadas Litoraneas (Regiao dos Lagos)
cidade(rio_bonito,             -22.7081, -42.6097).
cidade(saquarema,              -22.9203, -42.5103).
cidade(araruama,               -22.8728, -42.3431).
cidade(cabo_frio,              -22.8894, -42.0286).
cidade(buzios,                 -22.7469, -41.8817).
cidade(rio_das_ostras,         -22.5269, -41.9450).
cidade(casimiro_de_abreu,      -22.4806, -42.2042).

% Norte e Noroeste Fluminense
cidade(macae,                  -22.3708, -41.7869).
cidade(campos_dos_goytacazes,  -21.7622, -41.3181).
cidade(sao_fidelis,            -21.6458, -41.7469).
cidade(santo_antonio_de_padua, -21.5394, -42.1803).
cidade(itaperuna,              -21.2050, -41.8878).

% Centro-Sul e Medio Paraiba (Sul Fluminense)
cidade(vassouras,              -22.4039, -43.6628).
cidade(valenca,                -22.2456, -43.7006).
cidade(pirai,                  -22.6292, -43.8981).
cidade(volta_redonda,          -22.5231, -44.1042).
cidade(barra_mansa,            -22.5442, -44.1714).
cidade(resende,                -22.4689, -44.4469).

% Costa Verde
cidade(mangaratiba,            -22.9597, -44.0406).
cidade(angra_dos_reis,         -23.0067, -44.3181).
cidade(paraty,                 -23.2178, -44.7131).

% Regiao Metropolitana
estrada(rio_de_janeiro,        niteroi,                 17).
estrada(rio_de_janeiro,        duque_de_caxias,         24).
estrada(rio_de_janeiro,        nova_iguacu,             40).
estrada(rio_de_janeiro,        itaguai,                 72).
estrada(niteroi,               sao_goncalo,             12).
estrada(niteroi,               marica,                  42).
estrada(sao_goncalo,           itaborai,                27).
estrada(duque_de_caxias,       nova_iguacu,             20).
estrada(duque_de_caxias,       mage,                    36).
estrada(nova_iguacu,           itaguai,                 42).
estrada(mage,                  itaborai,                35).
estrada(marica,                itaborai,                32).

% Subida da serra e Regiao Serrana
estrada(duque_de_caxias,       petropolis,              45).
estrada(mage,                  teresopolis,             58).
estrada(itaborai,              cachoeiras_de_macacu,    48).
estrada(petropolis,            teresopolis,             50).
estrada(petropolis,            tres_rios,               66).
estrada(teresopolis,           nova_friburgo,           75).
estrada(cachoeiras_de_macacu,  nova_friburgo,           50).
estrada(nova_friburgo,         cantagalo,               60).
estrada(tres_rios,             cantagalo,              115).

% Baixadas Litoraneas (Regiao dos Lagos)
estrada(itaborai,              rio_bonito,              32).
estrada(marica,                saquarema,               45).
estrada(rio_bonito,            araruama,                45).
estrada(rio_bonito,            casimiro_de_abreu,       60).
estrada(saquarema,             araruama,                26).
estrada(araruama,              cabo_frio,               42).
estrada(cabo_frio,             buzios,                  26).
estrada(cabo_frio,             rio_das_ostras,          48).
estrada(buzios,                rio_das_ostras,          34).
estrada(casimiro_de_abreu,     rio_das_ostras,          32).
estrada(casimiro_de_abreu,     macae,                   52).
estrada(rio_das_ostras,        macae,                   30).

% Norte e Noroeste Fluminense
estrada(macae,                 campos_dos_goytacazes,  105).
estrada(campos_dos_goytacazes, sao_fidelis,             55).
estrada(campos_dos_goytacazes, itaperuna,              102).
estrada(sao_fidelis,           santo_antonio_de_padua,  60).
estrada(santo_antonio_de_padua, itaperuna,              58).
estrada(cantagalo,             santo_antonio_de_padua,  80).

% Centro-Sul e Medio Paraiba
estrada(tres_rios,             valenca,                 72).
estrada(valenca,               vassouras,               38).
estrada(vassouras,             pirai,                   50).
estrada(pirai,                 nova_iguacu,             70).
estrada(pirai,                 volta_redonda,           32).
estrada(volta_redonda,         barra_mansa,             12).
estrada(barra_mansa,           resende,                 38).

% Costa Verde
estrada(itaguai,               mangaratiba,             40).
estrada(mangaratiba,           angra_dos_reis,          60).
estrada(angra_dos_reis,        paraty,                 100).
estrada(barra_mansa,           angra_dos_reis,          90).
