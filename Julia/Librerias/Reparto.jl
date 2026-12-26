#============================================================================

Reparto.jl — repartir un secreto entre varios

El secreto es el valor en 0 de un polinomio sorteado; cada persona se lleva el
valor en otro punto. Todo, con restos de un primo p.

    include("Reparto.jl")
    partes = repartir(7, 3, 5, 31)          # 3 de 5: [(1, …), …, (5, …)]
    juntar(partes[[1, 3, 4]], 31)           # 7

============================================================================#

include("Polinomios.jl")
using Random

"""
    repartir(secreto, k, n, p; azar) -> Vector{Tuple{Int,Int}}

`n` partes de un secreto entre 0 y p − 1, de modo que hagan falta `k`.
"""
function repartir(secreto, k, n, p; azar = Random.default_rng())
    f = [secreto; rand(azar, 0:p-1, k - 1)]
    return [(x, evaluar(f, x, p)) for x in 1:n]
end

"""
    juntar(partes, p) -> Int

El secreto, a partir de las partes: el valor en 0 del polinomio que pasa por
ellas.
"""
juntar(partes, p) = interpolar(first.(partes), last.(partes), p)[1]

"""
    posibles(partes, k, p) -> Dict

Cuántos polinomios de `k` coeficientes pasan por las partes conocidas, según el
secreto que esconden. Los prueba todos: solo para `p` y `k` pequeños.
"""
function posibles(partes, k, p)
    cuenta = Dict(s => 0 for s in 0:p-1)
    for f in Iterators.product(ntuple(_ -> 0:p-1, k)...)
        if all(evaluar(collect(f), x, p) == y for (x, y) in partes)
            cuenta[f[1]] += 1
        end
    end
    return cuenta
end
