# Create the .sql file with the documented queries and procedures

-- ==========================================
-- EJERCICIO 1: Inmuebles Premium Disponibles
-- Objetivo: Identificar propiedades de alto valor (> $40,000) 
-- que estén listas para la venta inmediata.
-- ==========================================
select a.municipio, a.nombre_sector, b.tipo_inmueble, b.precio_referencia 
from sectores a
inner join inmuebles b on a.id_sector = b.id_sector
where b.precio_referencia > 40000 and b.estado = 'Disponible';

-- ==========================================
-- EJERCICIO 2: Ranking de Costo por Metro Cuadrado
-- Objetivo: Determinar qué municipios tienen el suelo más costoso
-- mediante el cálculo del promedio ponderado por zona.
-- ==========================================
select a.municipio, round(sum(b.precio_referencia)/sum(b.metros_cuadrados),2) as precio_m2_promedio
from sectores a
inner join inmuebles b on a.id_sector = b.id_sector
group by a.municipio
order by precio_m2_promedio desc;

-- ==========================================
-- EJERCICIO 3: Análisis de Margen de Negociación
-- Objetivo: Detectar ventas donde el monto final fue menor al 
-- precio de lista, midiendo la flexibilidad comercial.
-- ==========================================
select a.id_inmueble, a.precio_referencia, b.monto_final 
from inmuebles a
inner join operaciones b on a.id_inmueble = b.id_inmueble
where b.monto_final < a.precio_referencia;

-- ==========================================
-- EJERCICIO 4: Valor de Vida del Cliente (LTV)
-- Objetivo: Totalizar la inversión captada por cada cliente
-- en concepto de compras directas.
-- ==========================================
select a.nombre_completo, sum(b.monto_final) as inversion_total
from clientes a
inner join operaciones b on a.id_cliente = b.id_cliente
where b.tipo_operacion = 'Venta'
group by a.nombre_completo;

-- ==========================================
-- EJERCICIO 5: Ciclo de Venta (Time-to-Sell)
-- Objetivo: Calcular la velocidad de mercado midiendo los días
-- transcurridos entre la publicación y el cierre.
-- ==========================================
select a.id_inmueble, b.fecha_cierre - a.fecha_publicacion as dias_en_vender 
from inmuebles a
inner join operaciones b on a.id_inmueble = b.id_inmueble;

-- ==========================================
-- EJERCICIO 6: Filtro de Oportunidades Específicas
-- Objetivo: Filtrar apartamentos modernos (< 15 años) o ubicados
-- en sectores estratégicos (ID 6 o 7) que estén disponibles.
-- ==========================================
select * from inmuebles
where tipo_inmueble = 'Apartamento' and estado = 'Disponible' 
and (antiguedad_anios <= 15 or id_sector = 6 or id_sector = 7);

-- ==========================================
-- EJERCICIO 7: Función de Valor Unitario
-- Objetivo: Automatizar el cálculo del precio por metro cuadrado 
-- para cualquier inmueble mediante su identificador.
-- ==========================================
create or replace function fn_precio_m2(id_inmu integer)
returns numeric
as
$$
declare
    precio_mts2 numeric;
begin
    select round(precio_referencia/metros_cuadrados,2) into precio_mts2 
    from inmuebles
    where id_inmueble = id_inmu;

    return precio_mts2;
end;
$$ language plpgsql;

-- Ejemplo de uso:
-- select * from fn_precio_m2(1);

-- ==========================================
-- EJERCICIO 8: Procedimiento de Cierre de Venta
-- Objetivo: Ejecutar una transacción segura que actualiza el estado 
-- del inmueble y registra la operación simultáneamente.
-- ==========================================
create or replace procedure sp_registrar_venta(id_inmu integer, id_clien integer, monto_acor numeric)
as
$$
declare
    estado_actual varchar;
begin
    select estado into estado_actual from inmuebles
    where id_inmueble = id_inmu;

    if (estado_actual = 'Disponible') then
        update inmuebles set estado = 'Vendido' where id_inmueble = id_inmu;
        insert into operaciones (id_inmueble, id_cliente, tipo_operacion, fecha_cierre, monto_final)
        values (id_inmu, id_clien, 'Venta', current_date, monto_acor);
        commit;
    else 
        raise notice 'El inmueble no está disponible para la venta.';
        rollback;
    end if;
end;
$$ language plpgsql;

-- Ejemplo de uso:
-- call sp_registrar_venta(1, 2, 50000);

-- ==========================================
-- EJERCICIO 9: Cálculo de Rentabilidad Anual (Yield)
-- Objetivo: Estimar el retorno de inversión porcentual bruto 
-- basado en el canon de arrendamiento y el precio de adquisición.
-- ==========================================
create or replace function fn_rentabilidad_bruta(id_inmue integer, monto numeric)
returns numeric
as 
$$
declare 
    precio_compra numeric;
    yield numeric;
begin
    select precio_referencia into precio_compra from inmuebles
    where id_inmueble = id_inmue;

    yield = round((monto * 12) / precio_compra * 100, 2);

    return yield;
end;
$$ language plpgsql;

-- Ejemplo de uso:
-- select * from fn_rentabilidad_bruta(1, 200);

-- ==========================================
-- EJERCICIO 10: Ajuste Dinámico de Precios por Sector
-- Objetivo: Aplicar correcciones masivas de precio en sectores 
-- con baja rotación para incentivar la demanda.
-- ==========================================
create or replace procedure sp_ajuste_mercado(id_sec integer, porcen numeric)
as
$$
declare
    factor_descuento numeric;
begin
    if (porcen > 0) then
        factor_descuento = round(porcen / 100, 2);
        
        update inmuebles 
        set precio_referencia = precio_referencia - (precio_referencia * factor_descuento)
        where id_sector = id_sec and estado = 'Disponible';
        
        commit;
        raise notice 'Se ha aplicado un descuento del % % correctamente al sector %', porcen, '%', id_sec;
    else
        raise notice 'El porcentaje debe ser mayor a 0.';
    end if;
end;
$$ language plpgsql;

-- Ejemplo de uso:
-- call sp_ajuste_mercado(6, 5);


