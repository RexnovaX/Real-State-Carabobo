
# 📑 Documentación de Lógica DAX - Dashboard Inmobiliario

## 🏠 Tabla: Inmuebles (`public inmuebles`)

### 1. Precio por metros cuadrados
**Descripción:** Calcula el valor unitario de la propiedad para comparativas de mercado.
```dax
Precio por metros cuadrados = 'public inmuebles'[precio_referencia] / 'public inmuebles'[metros_cuadrados]
```

### 2. Valoración (Estrellas de Inversión)
**Descripción:** Clasifica el atractivo del inmueble (1-5 estrellas) basado en la relación entre el costo por m² y su antigüedad.
```dax
valoracion = 
VAR Estrella_Llena = "⭐" 
VAR Estrella_Vacia = UNICHAR(9734) 
VAR Precio = 'public inmuebles'[Precio por metros cuadrados]
VAR Antiguedad = 'public inmuebles'[antiguedad_anios]

RETURN
SWITCH( TRUE(),
    Precio <= 250 && Antiguedad <= 10, 
        REPT(Estrella_Llena, 5),
    Precio <= 350 && Antiguedad <= 15, 
        REPT(Estrella_Llena, 4) & REPT(Estrella_Vacia, 1),
    (Precio > 350 && Antiguedad <= 10) || (Precio <= 250 && Antiguedad > 15), 
        REPT(Estrella_Llena, 3) & REPT(Estrella_Vacia, 2),
    Precio > 350 && Precio <= 500 && Antiguedad > 15, 
        REPT(Estrella_Llena, 2) & REPT(Estrella_Vacia, 3),
    REPT(Estrella_Llena, 1) & REPT(Estrella_Vacia, 4)
)
```

### 3. Días sin vender
**Descripción:** Métrica de exposición para inmuebles en estado "Disponible".
```dax
Dias sin vender = IF('public inmuebles'[estado]="Disponible", DATEDIFF('public inmuebles'[fecha_publicacion], NOW(), DAY))
```

## 💰 Tabla: Operaciones (`public operaciones`)

### 1. Margen de Negociación y Yield
**Descripción:** Para ventas, calcula el descuento real sobre el precio de lista. Para alquileres, calcula el retorno anual (Yield) sobre el precio de referencia.
```dax
Margen de Negociación y Yield = 
IF('public operaciones'[tipo_operacion]="Venta",
    ('public operaciones'[precio_publicado] - 'public operaciones'[monto_final]) / 'public operaciones'[precio_publicado] * 100,
    ('public operaciones'[monto_final] * 12) / 'public operaciones'[precio_publicado] * 100
)
```

### 2. Valoración venta/alquiler (Eficiencia de Operación)
**Descripción:** Califica el éxito del cierre considerando el margen y el tiempo transcurrido en el mercado.
```dax
Valoracion venta/alquiler = 
VAR Estrella_Llena = "⭐" 
VAR Estrella_Vacia = UNICHAR(9734) 
VAR operacion = 'public operaciones'[tipo_operacion]
VAR dias_en_mercado = 'public operaciones'[Dias en vender]
VAR margen = 'public operaciones'[Margen de Negociación y Yield]

RETURN
IF(operacion = "Alquiler",
    SWITCH(TRUE(),
        margen >= 12, REPT(Estrella_Llena, 5),
        margen >= 8, REPT(Estrella_Llena, 4) & REPT(Estrella_Vacia, 1),
        margen >= 5, REPT(Estrella_Llena, 3) & REPT(Estrella_Vacia, 2),
        margen >= 3, REPT(Estrella_Llena, 2) & REPT(Estrella_Vacia, 3),
        REPT(Estrella_Llena, 1) & REPT(Estrella_Vacia, 4) 
    ),
    IF(operacion = "Venta",
        SWITCH(TRUE(),
            margen < 0 && dias_en_mercado <= 90, REPT(Estrella_Llena, 5),
            margen < 0 && dias_en_mercado > 90, REPT(Estrella_Llena, 4) & REPT(Estrella_Vacia, 1),
            margen <= 2 && dias_en_mercado <= 30, REPT(Estrella_Llena, 5),
            margen <= 8 && dias_en_mercado <= 60, REPT(Estrella_Llena, 4) & REPT(Estrella_Vacia, 1),
            margen <= 15 && dias_en_mercado <= 90, REPT(Estrella_Llena, 3) & REPT(Estrella_Vacia, 2),
            margen <= 20, REPT(Estrella_Llena, 2) & REPT(Estrella_Vacia, 3),
            margen > 20, REPT(Estrella_Llena, 1) & REPT(Estrella_Vacia, 4),
            REPT(Estrella_Llena, 2) & REPT(Estrella_Vacia, 3)
        ),
        "Sin Datos"
    )
)
```
## 📍 Tabla: Sectores (`public sectores`)

### 1. Ubicación Completa
**Descripción:** Concatenación para geolocalización precisa en mapas.
```dax
Ubicación Completa = 'public sectores'[nombre_sector] & ", " & 'public sectores'[municipio] & ", Carabobo, Venezuela"
```


## 📈 Medidas Globales (`Measures`)
```
Ingresos proemdio por Venta = sumx('public operaciones',[Ingresos Totales]/COUNTROWS('public operaciones'))
```
```
Ingresos Totales = sum('public operaciones'[monto_final])
```
```
Inmubles Totales = COUNTROWS('public inmuebles')
```
```
Promedio de metros cuadrados = average('public inmuebles'[metros_cuadrados])
```
```
Valor inventario disponible = CALCULATE(sum('public inmuebles'[precio_referencia]),'public inmuebles'[estado]="Disponible")
```