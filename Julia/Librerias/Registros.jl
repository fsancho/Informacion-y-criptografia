#============================================================================

Registros.jl — fabricar una lista larga de bits a partir de unos pocos

Un registro guarda sus últimos L bits. El siguiente es la suma, sin llevar, de
algunos de ellos: los que están a las distancias que dicen las `tomas`.

    include("Registros.jl")
    fabricar([1, 0, 0, 0, 0], [3, 5], 40)   # cuarenta bits, con cinco
    periodo([1, 0, 0, 0, 0], [3, 5])        # 31: cuándo se repite
    s = fabricar([1, 0, 0, 0, 0], [3, 5], 40)
    berlekamp_massey(s)                     # (5, [3, 5]): lo descubre

============================================================================#

include("Letras.jl")

"""
    fabricar(semilla, tomas, n) -> Vector{Int}

Los `n` primeros bits de un registro que empieza por la `semilla`.
"""
function fabricar(semilla, tomas, n)
    s = Vector{Int}(undef, max(n, length(semilla)))
    s[eachindex(semilla)] = semilla
    for i in length(semilla)+1:n
        s[i] = 0
        for t in tomas
            s[i] ⊻= s[i-t]
        end
    end
    return s[1:n]
end

"""
    periodo(semilla, tomas) -> Int

Cada cuántos bits vuelve el registro a estar como al principio. La mayor de las
tomas tiene que ser la longitud de la semilla.
"""
function periodo(semilla, tomas)
    estado, pasos = copy(semilla), 0
    while true
        nuevo = reduce(xor, estado[end+1-t] for t in tomas)
        popfirst!(estado)
        push!(estado, nuevo)
        pasos += 1
        estado == semilla && return pasos
    end
end

"""
    berlekamp_massey(s) -> (L, tomas)

El registro más corto que fabrica la lista de bits `s`. Va leyendo la lista y,
cada vez que su registro se equivoca, lo arregla sumándole uno anterior.
"""
function berlekamp_massey(s)
    c, b = [1], [1]                 # el registro actual y el de antes
    L, hace = 0, 1                  # su longitud; pasos desde el último cambio
    for i in eachindex(s)
        falla = 0
        for j in 0:min(L, length(c) - 1)
            falla ⊻= c[j+1] & s[i-j]
        end
        if falla == 0
            hace += 1
            continue
        end
        nuevo = [c; zeros(Int, max(0, length(b) + hace - length(c)))]
        nuevo[hace+1:hace+length(b)] .⊻= b
        if 2L <= i - 1
            b, L, hace = c, i - L, 1
        else
            hace += 1
        end
        c = nuevo
    end
    return L, findall(==(1), c[2:end])
end

"""
    a_bits(mensaje) -> Vector{Int}

Cinco bits por letra.
"""
a_bits(mensaje) = [m >> k & 1 for m in numeros(mensaje) for k in 4:-1:0]

"""
    a_letras(bits) -> String

Al revés que `a_bits`. Un grupo de cinco que no es una letra sale como «·».
"""
function a_letras(bits)
    letras = Char[]
    for i in 1:5:length(bits)-4
        v = foldl((a, b) -> 2a + b, bits[i:i+4])
        push!(letras, v < 27 ? ABC[v+1] : '·')
    end
    return String(letras)
end

"""
    mezclar(a, b, c) -> Vector{Int}

Tres listas en una: donde `a` vale 1 se toma el bit de `b`; donde vale 0, el de
`c`. Una mezcla así no es una suma.
"""
mezclar(a, b, c) = [x == 1 ? y : z for (x, y, z) in zip(a, b, c)]
