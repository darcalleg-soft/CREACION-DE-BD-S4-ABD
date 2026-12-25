-- S03 · Cassandra (MV6). Ejecutar con un rol administrador: cqlsh 192.168.56.16 -f cql/01_eventos.cql
CREATE KEYSPACE IF NOT EXISTS cooperativa_eventos
  WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};   -- 1 nodo
CREATE TABLE IF NOT EXISTS cooperativa_eventos.eventos_por_socio_y_dia (
  socio_id int, dia date, momento timestamp, evento_id timeuuid, canal text, detalle text, tipo text,
  PRIMARY KEY ((socio_id, dia), momento, evento_id)
) WITH CLUSTERING ORDER BY (momento DESC, evento_id DESC);
-- Usuario técnico: créalo a mano para no dejar la clave en el repositorio.
--   CREATE ROLE svc_eventos WITH LOGIN = true AND PASSWORD = '<clave>';
-- GRANT MODIFY ON TABLE cooperativa_eventos.eventos_por_socio_y_dia TO svc_eventos;
