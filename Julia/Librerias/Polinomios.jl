#============================================================================

Polinomios.jl — cuentas con restos de un primo, y mensajes que son polinomios

Un polinomio es la lista de sus coeficientes, del término independiente en
adelante: [2, 0, 3] es 2 + 3x². Todas las cuentas se hacen con los restos de
dividir entre un primo p.

    include("Polinomios.jl")
    evaluar([2, 0, 3], 4, 11)               # 2 + 3·16 = 50, y deja resto 6
    interpolar([1, 2, 3], [5, 3, 7], 11)    # el que pasa por tres puntos
    ys = enviar([7, 1, 4], 7, 11)           # tres datos en siete valores
    corregir(1:7, ys, 3, 11)                # los recupera, con hasta 2 errores

============================================================================#

"""
    evaluar(a, x, p) -> Int

El valor del polinomio `a` en `x`, módulo `p`.
"""
evaluar(a, x, p) = foldr((c, v) -> mod(v * x + c, p), a; init = 0)

"""
    por(a, b, p) -> Vector{Int}

El producto de dos polinomios, módulo `p`.
"""
function por(a, b, p)
    c = zeros(Int, length(a) + length(b) - 1)
    for i in eachindex(a), j in eachindex(b)
        c[i+j-1] = mod(c[i+j-1] + a[i] * b[j], p)
    end
    return c
end

"""
    interpolar(xs, ys, p) -> Vector{Int}

El único polinomio con menos coeficientes que puntos que pasa por todos los
puntos (x, y). Es la fórmula de Lagrange: un sumando por punto, que vale lo que
debe en el suyo y cero en los demás.
"""
function interpolar(xs, ys, p)
    total = zeros(Int, length(xs))
    for i in eachindex(xs)
        sumando = [mod(ys[i], p)]
        for j in eachindex(xs)
            j == i && continue
            entre = invmod(mod(xs[i] - xs[j], p), p)
            sumando = por(sumando, [mod(-xs[j] * entre, p), entre], p)
        end
        total = mod.(total .+ sumando, p)
    end
    return total
end

"""
    enviar(datos, n, p) -> Vector{Int}

Los datos, como coeficientes de un polinomio, evaluado en 1, 2, …, n.
"""
enviar(datos, n, p) = [evaluar(datos, x, p) for x in 1:n]

"""
    resolver(A, b, p) -> Vector{Int} o nothing

Una solución del sistema A·x = b módulo `p`, por eliminación; si sobran
incógnitas, las pone a cero.
"""
function resolver(A, b, p)
    M, filas, pivotes = mod.(hcat(A, b), p), 1, Int[]
    for c in axes(A, 2)
        f = findfirst(i -> M[i, c] != 0, filas:size(M, 1))
        f === nothing && continue
        f += filas - 1
        M[[filas, f], :] = M[[f, filas], :]
        M[filas, :] = mod.(M[filas, :] .* invmod(M[filas, c], p), p)
        for i in axes(M, 1)
            i != filas && (M[i, :] = mod.(M[i, :] .- M[i, c] .* M[filas, :], p))
        end
        push!(pivotes, c)
        filas += 1
        filas > size(M, 1) && break
    end
    any(M[i, end] != 0 for i in filas:size(M, 1)) && return nothing
    x = zeros(Int, size(A, 2))
    x[pivotes] = M[1:length(pivotes), end]
    return x
end

"""
    dividir_polinomios(a, b, p) -> (cociente, resto)

La división de dos polinomios, módulo `p`. El último coeficiente de `b` no
puede ser cero.
"""
function dividir_polinomios(a, b, p)
    resto, entre = copy(a), invmod(b[end], p)
    cociente = zeros(Int, max(1, length(a) - length(b) + 1))
    for k in length(a)-length(b)+1:-1:1
        q = mod(resto[k+length(b)-1] * entre, p)
        cociente[k] = q
        resto[k:k+length(b)-1] = mod.(resto[k:k+length(b)-1] .- q .* b, p)
    end
    return cociente, resto
end

"""
    corregir(xs, ys, k, p) -> Vector{Int} o nothing

Los `k` datos de un mensaje del que han llegado los valores `ys` en `xs`,
aunque algunos sean falsos: hasta la mitad de los que sobran. Busca dos
polinomios N y E con N(x) = y·E(x) en todos los puntos (Berlekamp y Welch): E
se anula en los puntos falsos, y N/E es el mensaje.
"""
function corregir(xs, ys, k, p)
    t = (length(xs) - k) ÷ 2
    # incógnitas: k + t coeficientes de N y t de E, que empieza por xᵗ
    A = [j <= k + t ? powermod(x, j - 1, p) :
         mod(-y * powermod(x, j - k - t - 1, p), p)
         for (x, y) in zip(xs, ys), j in 1:k+2t]
    b = [mod(y * powermod(x, t, p), p) for (x, y) in zip(xs, ys)]
    s = resolver(A, b, p)
    s === nothing && return nothing
    mensaje, resto = dividir_polinomios(s[1:k+t], [s[k+t+1:end]; 1], p)
    return all(==(0), resto) ? mensaje[1:k] : nothing
end
