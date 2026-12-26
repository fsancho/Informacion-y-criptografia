#============================================================================

Rsa.jl — un candado que cualquiera cierra y solo una persona abre

    include("Rsa.jl")
    publica, privada = fabricar_llaves(big(1009), big(2003), 5)
    c = cerrar(123456, publica)
    abrir(c, privada)                       # 123456
    factor_fermat(2021027)                  # 1009: los dos eran parecidos
    factor_rho(big(2021027))                # el mismo, por otro camino

============================================================================#

include("Acuerdo.jl")
include("Letras.jl")

"""
    bezout(a, b) -> (d, x, y)

El máximo común divisor de a y b, y dos números con a·x + b·y = d. Es el
algoritmo de Euclides, guardando las cuentas.
"""
function bezout(a, b)
    b == 0 && return a, one(a), zero(a)
    d, x, y = bezout(b, mod(a, b))
    return d, y, x - (a ÷ b) * y
end

"""
    fabricar_llaves(p, q, e) -> (publica, privada)

Con dos primos distintos: la llave pública (n, e) y la privada (n, d).
"""
function fabricar_llaves(p, q, e)
    vueltas = (p - 1) * (q - 1)
    d, x, _ = bezout(oftype(p, e), vueltas)
    d == 1 || error("con esos primos, $e no sirve: comparte divisores")
    return (n = p * q, e = oftype(p, e)), (n = p * q, d = mod(x, vueltas))
end

"Cifrar con la llave pública: m^e, con restos de n."
cerrar(m, publica) = potencia(m, publica.e, publica.n)

"Descifrar con la privada: c^d, con restos de n."
abrir(c, privada) = potencia(c, privada.d, privada.n)

"""
    a_numero(mensaje) -> BigInt

Las letras como cifras en base 27 (con un 1 delante, para no perder las A).
"""
a_numero(mensaje) = foldl((v, c) -> 27v + c, numeros(mensaje); init = big(1))

"Al revés que `a_numero`."
a_mensaje(v) = texto(Int.(reverse(digits(big(v); base = 27))[2:end]))

"""
    factor_tanteo(n) -> (factor, pasos)

El menor divisor de n mayor que 1, probando.
"""
function factor_tanteo(n)
    d, pasos = oftype(n, 2), 1
    while d * d <= n
        n % d == 0 && return d, pasos
        d += 1
        pasos += 1
    end
    return n, pasos
end

"""
    factor_fermat(n; tope = 10^7) -> (factor, pasos) o nothing

Busca n = a² − b² empezando por la a más pequeña posible (n impar): es rápido
si los dos factores se parecen.
"""
function factor_fermat(n; tope = 10^7)
    a = isqrt(n)
    a * a < n && (a += 1)
    for pasos in 1:tope
        resto = a * a - n
        b = isqrt(resto)
        b * b == resto && return a - b, pasos
        a += 1
    end
    return nothing
end

"""
    factor_rho(n; c = 1) -> (factor, pasos)

El método rho de Pollard: una lista que parece sorteada y que, mirada con
restos del factor escondido, se repite mucho antes que con restos de n.
"""
function factor_rho(n; c = 1)
    f(x) = mod(widemul(x, x) + c, n) % typeof(n)
    lento, rapido, pasos = oftype(n, 2), oftype(n, 2), 0
    while true
        lento, rapido = f(lento), f(f(rapido))
        pasos += 1
        d = gcd(lento - rapido, n)
        d == n && return factor_rho(n; c = c + 1)
        d > 1 && return d, pasos
    end
end

"El primer primo a partir de `desde`."
function siguiente_primo(desde)
    n = desde
    while !es_primo(n)
        n += 1
    end
    return n
end
