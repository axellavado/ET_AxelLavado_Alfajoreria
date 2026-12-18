# Alfajorería — Pedidos y pagos

Aplicación de escritorio para administrar productos (alfajores y cajas), clientes, pedidos y pagos. Aplica abstracción, encapsulamiento, herencia y polimorfismo, con arquitectura MVC y persistencia en MySQL (XAMPP).

**Integrantes:** _(completar)_  **Curso / Profesor:** _(completar)_

## Ejecutar

Requiere XAMPP con el módulo **MySQL** iniciado (guía completa en [docs/mysql-xampp.md](docs/mysql-xampp.md)) y Python 3.12 o superior con Tkinter (en Windows y macOS ya viene incluido; en Linux: `sudo apt install python3-tk`).

Forma rápida, sin instalar nada:

```bash
python main.py
```

O instalando el paquete:

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\Activate.ps1
python -m pip install -e .
alfajoreria
```

La ventana usa la base `alfajoreria` de MySQL (se crea sola la primera vez; los datos de conexión están en `config_db.json`). Cada operación guarda en la base lo que cambió. Para copiar los JSON existentes a la base: `python -m alfajoreria.migrar_json`.

```bash
python -m unittest discover -s tests -v    # pruebas
alfajoreria-demo                           # flujo completo sin ventanas
```

Si no instalaste el paquete, usa `PYTHONPATH=src python -m unittest discover -s tests -v` y `PYTHONPATH=src python -m alfajoreria.demo`.

## Pantallas

Inicio (panel de ventas del año), Productos, Clientes, Pedidos, Detalle del pedido, Pagos y Registro Voucher. El menú **Módulos** (y la barra lateral) cambia de pantalla. Las tablas usan `ttk.Treeview` y los avisos usan `messagebox`.

## Registro Voucher

Lista los pedidos con pago aprobado (los más recientes primero). Al elegir uno se muestra su comprobante de venta: cliente, detalle de productos, subtotal, descuento VIP (si corresponde), total, medio de pago, referencia, fecha y estado del pago. El botón **Guardar voucher (.txt)** lo deja en un archivo para entregarlo al cliente. Un pedido pagado y luego cancelado deja de aparecer, porque ya no es una venta. El texto se arma en `modelo/voucher.py`.

## Panel de ventas

La pantalla de Inicio muestra, para el año elegido (por defecto el actual): ventas pagadas, ingresos, pagos rechazados, tasa de rechazo, un gráfico de pagos por mes, el detalle por medio de pago y los últimos movimientos. Cada pedido guarda su fecha y la fecha de pago, y cada pago rechazado queda registrado en el pedido. Un pedido pagado y luego cancelado no cuenta como venta.

La carpeta `data/` parte sin pedidos, así que el panel aparece vacío. Para ver el panel con datos de ejemplo de 2026, copia el contenido de `data_demo/` dentro de `data/` (reemplazando los archivos).

## Estados del pedido

```text
CREADO → PAGADO → EN_PREPARACION
   └──────────────→ CANCELADO
```

Se puede cancelar en Creado, Pagado y En preparación (regla del modelo; la pantalla Seguimiento se reemplazó por Registro Voucher).

## Reglas de negocio

1. No se agrega una cantidad mayor que el stock disponible, contando lo ya comprometido en otros pedidos creados.
2. El stock nunca queda negativo.
3. Un pedido puede tener varias líneas. El precio de cada línea queda congelado al agregarla.
4. Total = subtotal − descuento. Un cliente VIP tiene 10% de descuento sobre el subtotal.
5. Un pedido no se paga dos veces. Un pago rechazado no confirma la compra ni descuenta inventario.
6. El stock se descuenta solo cuando el pago queda aprobado, y una sola vez. Si ese descuento no puede completarse, el cobro se anula.
7. Cancelar un pedido pagado restituye el stock una sola vez.
8. Una operación inválida muestra el error y la aplicación sigue abierta.

## Pilares de POO

| Pilar | Dónde se ve |
| --- | --- |
| Abstracción | `Producto` y `MetodoPago` son clases abstractas (`abc`). No se instancian. |
| Encapsulamiento | El estado, el stock y el pago se cambian con métodos. No hay setters públicos. |
| Herencia | `AlfajorIndividual` y `CajaAlfajores` especializan `Producto`. `PagoTarjeta`, `PagoEfectivo` y `PagoTransferencia` especializan `MetodoPago`. |
| Polimorfismo | `Pedido.cobrar` llama a `procesar` sin saber qué medio concreto recibió. |
| Composición | Un `Pedido` contiene varios `DetallePedido`. |

`PagoTransferencia` se agregó implementando `MetodoPago`. Las otras clases de pago no se modifican para aceptarla. Explicación completa en [docs/explicacion-pilares.md](docs/explicacion-pilares.md).

## Estructura

```text
main.py                          atajo para abrir la aplicación
src/alfajoreria/modelo/          entidades, reglas, voucher y Alfajoreria (sin Tkinter)
src/alfajoreria/persistencia/    MySQL (principal) y JSON (respaldo)
src/alfajoreria/controladores/   traducción de la interfaz al modelo
src/alfajoreria/vista/           ventanas Tkinter y ttk
data/                            datos JSON de ejemplo / respaldo
database/alfajoreria.sql         tablas MySQL (importable en phpMyAdmin)
config_db.json                   conexión a MySQL
tests/                           reglas, persistencia, arquitectura y recorrido de pantallas
docs/                            diagrama UML y explicación de los pilares
```

El modelo no importa Tkinter. Las pantallas no deciden stock, totales ni transiciones (hay una prueba que lo verifica).

## Cumplimiento de requerimientos

| Requerimiento | Dónde se cumple |
| --- | --- |
| RF01 Registrar alfajores y cajas | `Alfajoreria.registrar_producto`, pantalla Productos |
| RF02 Disponibilidad y stock no negativo | `Alfajoreria.stock_disponible`, `Producto.descontar_stock` |
| RF03 Clientes | `Cliente`, pantalla Clientes |
| RF04–RF05 Pedidos con varios productos | `Pedido`, `DetallePedido`, pantalla Pedidos |
| RF06 Subtotal, descuento y total | `Pedido.subtotal / descuento / total` |
| RF07–RF08 Pagos con tarjeta, efectivo y transferencia y simulación de rechazo | `modelo/pago.py`, pantalla Pagos |
| RF09 Ciclo de vida | `EstadoPedido`, `_TRANSICIONES`, `Alfajoreria.preparar / cancelar` |
| Voucher de venta | `modelo/voucher.py`, pantalla Registro Voucher |
| RF11–RF12 Descuento y restitución de stock | `Alfajoreria.pagar / cancelar` |
| RF13 Sin pagos duplicados ni operaciones inválidas | `Pedido.validar_puede_pagarse`, `_transicionar` |
| RF14–RF19 Interfaz gráfica, menú, `Treeview`, formularios validados, `messagebox`, tablas que se refrescan | `src/alfajoreria/vista/` |
| RF20–RF21 Persistencia y carga automática | `RepositorioMySQL` (tablas en `database/alfajoreria.sql`); `RepositorioJSON` como respaldo |
| RF22 Reglas independientes de las ventanas | `modelo/` sin Tkinter; `tests/test_alfajoreria.py::ArquitecturaTests` |
| Desafíos: VIP, pago rechazado, cancelación, transferencia | `Pedido`, `Alfajoreria.pagar`, `PagoTransferencia` |

## Evidencia de validaciones y manejo de errores

| Situación | Resultado | Prueba |
| --- | --- | --- |
| Precio negativo, stock negativo, nombre vacío, caja con 0 unidades | Error claro, no se crea el producto | `ValidacionesTests.test_productos_invalidos` |
| Texto en un campo numérico (`abc`, `1.500`, `-5`) | Mensaje en pantalla, la app sigue abierta | `ControladorTests.test_valida_textos_de_los_formularios` |
| Cliente sin nombre o con teléfono inválido | Error claro | `ValidacionesTests.test_cliente_invalido` |
| Agregar más unidades que el stock disponible | Se rechaza, el stock no cambia | `ReglasTests.test_no_vende_mas_que_el_stock_ni_lo_deja_negativo` |
| Dos pedidos que compiten por el mismo stock | El segundo no puede reservar lo ya comprometido | `ReglasTests.test_dos_pedidos_no_comprometen_el_mismo_stock` |
| Pagar dos veces | Error; el stock se descuenta una sola vez | `ReglasTests.test_no_se_paga_dos_veces` |
| Pago rechazado | Pedido sigue Creado y el stock intacto | `ReglasTests.test_pago_rechazado_no_confirma_ni_descuenta` |
| Falla el descuento de stock tras cobrar | El cobro se anula | `ReglasTests.test_si_el_descuento_falla_el_cobro_se_anula` |
| Preparar un pedido que no está pagado | Error de transición | `test_transiciones_invalidas` |
| Cancelar dos veces un pedido pagado | El stock vuelve una sola vez | `test_cancelar_pedido_pagado_restituye_stock_una_vez` |
| JSON dañado o con registros inválidos | Se deja respaldo `.bak`, se informa y la app abre | `PersistenciaTests` |
| Cerrar y volver a abrir | El stock no se descuenta otra vez | `test_guarda_y_recupera_sin_descontar_dos_veces` |

## Documentación

- [Conexión con MySQL y XAMPP](docs/mysql-xampp.md)
- [Diagrama de clases](docs/diagrama-uml.md)
- [Explicación de los pilares de POO](docs/explicacion-pilares.md)
