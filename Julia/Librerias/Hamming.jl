#============================================================================

Hamming.jl — bits de más que dicen dónde está el error

Una palabra es un vector de ceros y unos. Los lugares se numeran desde el 1.
Los que son potencias de dos (1, 2, 4, 8…) guardan comprobaciones; los demás,
datos.

    include("Hamming.jl")
    palabra = hamming([1, 0, 1, 1])     # siete bits
    palabra[6] ⊻= 1                     # el ruido cambia uno
    sindrome(palabra)                   # 6: dice cuál
    datos(arreglar(palabra))            # [1, 0, 1, 1]

============================================================================#

using Random

"""
    distancia(a, b) -> Int

La distancia de Hamming: en cuántos lugares se diferencian dos palabras.
"""
distancia(a, b) = count(a .!= b)

"""
    distancia_minima(codigo) -> Int

La menor distancia entre dos palabras distintas de una lista.
"""
distancia_minima(codigo) = minimum(distancia(codigo[i], codigo[j])
                                   for i in eachindex(codigo) for j in 1:i-1)

"""
    sindrome(palabra) -> Int

La suma sin llevar (en base dos) de los números de los lugares donde hay un 1.
Es 0 en las palabras buenas, y con un solo error es el lugar del error.
"""
sindrome(palabra) = reduce(xor, (i for (i, b) in enumerate(palabra) if b == 1);
                           init = 0)

"""
    hamming(bits) -> Vector{Int}

La palabra de Hamming que lleva esos datos: los pone en los lugares que no son
potencias de dos y ajusta las comprobaciones para que el síndrome sea 0.
"""
function hamming(bits)
    palabra, siguiente = Int[], 1
    while siguiente <= length(bits)
        if ispow2(length(palabra) + 1)
            push!(palabra, 0)                    # sitio de una comprobación
        else
            push!(palabra, bits[siguiente])
            siguiente += 1
        end
    end
    falta, lugar = sindrome(palabra), 1
    while lugar <= length(palabra)
        palabra[lugar] = falta & lugar == 0 ? 0 : 1
        lugar *= 2
    end
    return palabra
end

"""
    arreglar(palabra) -> Vector{Int}

Corrige el error que señala el síndrome, si señala alguno.
"""
function arreglar(palabra)
    buena, lugar = copy(palabra), sindrome(palabra)
    1 <= lugar <= length(palabra) && (buena[lugar] ⊻= 1)
    return buena
end

"""
    datos(palabra) -> Vector{Int}

Los bits de datos de una palabra: los de los lugares que no son potencias de 2.
"""
datos(palabra) = [b for (i, b) in enumerate(palabra) if !ispow2(i)]

"""
    estropear(palabra, p; azar) -> Vector{Int}

Cambia cada bit con probabilidad `p`, sin que un error influya en otro.
"""
estropear(palabra, p; azar = Random.default_rng()) =
    [rand(azar) < p ? 1 - b : b for b in palabra]
