#============================================================================

Control.jl — cifras de más que avisan de un error

Un CONTROL es una función que recibe una lista de cifras y da un valor. Quien
escribe el número añade ese valor; quien lo lee lo vuelve a calcular, y si no
coincide, algo se ha copiado mal.

    include("Control.jl")
    letra_dni(12345678)                     # 'Z'
    pesada([1, 3], 10)([4, 0, 0, 6])        # suma con pesos 1, 3, 1, 3…
    cuelan(pesada([1, 1], 10), 8)           # qué errores no nota un control

============================================================================#

using Random

const LETRAS_DNI = collect("TRWAGMYFPDXBNJZSQVHLCKE")

"""
    letra_dni(n) -> Char

La letra de un número de DNI: la que toca al resto de dividirlo entre 23.
"""
letra_dni(n) = LETRAS_DNI[mod(n, 23)+1]

"""
    numero(cifras) -> Int

El número que forman unas cifras: `numero([4, 0, 7])` es 407.
"""
numero(cifras) = foldl((n, c) -> 10n + c, cifras; init = 0)

"""
    dividir(m) -> Function

El control que da el resto de dividir el número entero entre `m`.
"""
dividir(m) = cifras -> mod(numero(cifras), m)

"""
    pesada(pesos, m) -> Function

El control que suma las cifras multiplicadas por unos pesos, que se repiten, y
se queda con el resto de dividir entre `m`.
"""
pesada(pesos, m) = cifras -> mod(sum(c * pesos[mod1(i, length(pesos))]
                                     for (i, c) in enumerate(cifras)), m)

"""
    cuelan(control, n; casos = 20_000, semilla = 1) -> NamedTuple

De los errores hechos en números sorteados de `n` cifras, qué parte NO nota el
control: al cambiar una cifra, al permutar dos seguidas, y al cambiar dos.
"""
function cuelan(control, n; casos = 20_000, semilla = 1)
    azar, no_notados, hechos = MersenneTwister(semilla), zeros(3), zeros(3)
    otra(c) = mod(c + rand(azar, 1:9), 10)
    for _ in 1:casos
        bien = rand(azar, 0:9, n)
        una, giro, dos = copy(bien), copy(bien), copy(bien)
        i = rand(azar, 1:n)
        una[i] = otra(una[i])
        j = rand(azar, 1:n-1)
        giro[j], giro[j+1] = giro[j+1], giro[j]
        a, b = randperm(azar, n)[1:2]
        dos[a], dos[b] = otra(dos[a]), otra(dos[b])
        for (k, mal) in enumerate((una, giro, dos))
            mal == bien && continue                  # (permutar dos iguales)
            hechos[k] += 1
            no_notados[k] += control(mal) == control(bien)
        end
    end
    una, giro, dos = no_notados ./ hechos
    return (; una, giro, dos)
end

"""
    iban_valido(cuenta) -> Bool

Si una cuenta bancaria internacional cuadra: se pasan las cuatro primeras
letras al final, cada letra se cambia por dos cifras (A = 10 … Z = 35) y el
número entero tiene que dejar resto 1 al dividirlo entre 97.
"""
function iban_valido(cuenta)
    limpia = filter(!isspace, uppercase(cuenta))
    girada = limpia[5:end] * limpia[1:4]
    cifras = join(isdigit(c) ? c : string(c - 'A' + 10) for c in girada)
    return mod(parse(BigInt, cifras), 97) == 1
end
