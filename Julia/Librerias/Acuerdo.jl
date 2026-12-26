#============================================================================

Acuerdo.jl — potencias con restos, y el camino de vuelta

Ir de x a g^x es rápido aunque x tenga cientos de cifras. Volver, el logaritmo
discreto, no se sabe hacer deprisa.

    include("Acuerdo.jl")
    potencia(4, 100, 467)                   # 4^100, y deja resto …
    p = primo_seguro(1000)                  # el primero desde ahí
    volver_a_ciegas(4, 25, p)               # la x de 4^x = 25, probando
    volver_a_saltos(4, 25, p)               # la misma, con √p pasos

============================================================================#

"El producto, y deja resto: sin que los números intermedios se desborden."
producto(a, b, p) = mod(widemul(a, b), p) % typeof(p)

"""
    potencia(g, x, p) -> Integer

El resto de g^x entre p, elevando al cuadrado: unas log₂(x) vueltas.
"""
function potencia(g, x, p)
    resultado, cuadrado = one(p), mod(g, p)
    while x > 0
        isodd(x) && (resultado = producto(resultado, cuadrado, p))
        cuadrado = producto(cuadrado, cuadrado, p)
        x >>= 1
    end
    return resultado
end

"""
    es_primo(n) -> Bool

Prueba de Miller y Rabin con doce bases fijas. Con números de hasta 23 cifras
no se equivoca nunca; con mayores, no se conoce ningún fallo por casualidad.
"""
function es_primo(n)
    n < 2 && return false
    bases = (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37)
    for b in bases
        n % b == 0 && return n == b
    end
    impar, dobles = n - 1, 0
    while iseven(impar)
        impar ÷= 2
        dobles += 1
    end
    return all(bases) do b
        x = potencia(b, impar, n)
        (x == 1 || x == n - 1) && return true
        for _ in 1:dobles-1
            x = potencia(x, 2, n)
            x == n - 1 && return true
        end
        return false
    end
end

"""
    primo_seguro(desde) -> Integer

El primer primo p desde ahí tal que (p − 1)/2 también es primo.
"""
function primo_seguro(desde)
    p = max(desde, oftype(desde, 7))
    p += mod(3 - p, 4)
    while !(es_primo(p) && es_primo((p - 1) ÷ 2))
        p += 4
    end
    return p
end

"""
    orden(g, p) -> Int

El menor exponente que devuelve g a 1. Lo busca paso a paso.
"""
function orden(g, p)
    x, k = mod(g, p), 1
    while x != 1
        x = producto(x, g, p)
        k += 1
    end
    return k
end

"""
    volver_a_ciegas(g, y, p) -> Int o nothing

La x con g^x = y, probando 0, 1, 2…
"""
function volver_a_ciegas(g, y, p)
    v = one(p)
    for x in 0:p-1
        v == y && return x
        v = producto(v, g, p)
    end
    return nothing
end

"""
    volver_a_saltos(g, y, p; tope = p - 1) -> Int o nothing

La misma x, con unos 2√tope pasos: apunta los primeros m valores de g^j, y
desde y va dando saltos de m hacia atrás hasta caer en uno apuntado.
"""
function volver_a_saltos(g, y, p; tope = p - 1)
    m = isqrt(tope) + 1
    apuntado, v = Dict{typeof(p),Int}(), one(p)
    for j in 0:m-1
        get!(apuntado, v, j)
        v = producto(v, g, p)
    end
    salto = potencia(invmod(g, p), m, p)
    v = y
    for i in 0:m
        haskey(apuntado, v) && return i * m + apuntado[v]
        v = producto(v, salto, p)
    end
    return nothing
end
