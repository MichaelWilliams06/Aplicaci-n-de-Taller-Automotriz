--
-- PostgreSQL database dump
--

\restrict btabdsK8ccUtJFnHM31j1JkOc40aCYfGNh17HxzYKCkpcuSL0osQbIT4vU3WjyE

-- Dumped from database version 16.10
-- Dumped by pg_dump version 16.10

-- Started on 2026-12-08 20:25:43

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 232 (class 1255 OID 238979)
-- Name: registrar_bitacora(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.registrar_bitacora() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

    INSERT INTO Bitacora(
        tabla_afectada,
        operacion,
        usuario,
        fecha_modificacion,
        consulta_realizada
    )
    VALUES(
        TG_TABLE_NAME,
        TG_OP,
        CURRENT_USER,
        CURRENT_TIMESTAMP,
        current_query()
    );

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;

END;
$$;


ALTER FUNCTION public.registrar_bitacora() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 225 (class 1259 OID 238959)
-- Name: bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.bitacora (
    id_bitacora bigint NOT NULL,
    tabla_afectada character varying(60),
    operacion character varying(10),
    usuario character varying(15),
    fecha_modificacion timestamp without time zone,
    consulta_realizada text
);


ALTER TABLE public.bitacora OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 238958)
-- Name: bitacora_id_bitacora_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.bitacora_id_bitacora_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.bitacora_id_bitacora_seq OWNER TO postgres;

--
-- TOC entry 4969 (class 0 OID 0)
-- Dependencies: 224
-- Name: bitacora_id_bitacora_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.bitacora_id_bitacora_seq OWNED BY public.bitacora.id_bitacora;


--
-- TOC entry 215 (class 1259 OID 238857)
-- Name: clientes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.clientes (
    dni integer NOT NULL,
    cli_nombre_completo character varying(50),
    apellido_paterno character varying(50),
    apellido_materno character varying(50),
    calle character varying(30),
    numero character(5),
    codigo_postal character(5)
);


ALTER TABLE public.clientes OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 238899)
-- Name: detalle; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.detalle (
    id_factura integer NOT NULL,
    id_servicio integer NOT NULL,
    cantidad smallint,
    precio_venta numeric(10,2)
);


ALTER TABLE public.detalle OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 238877)
-- Name: factura; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.factura (
    id_factura integer NOT NULL,
    dni integer NOT NULL,
    iva numeric(10,2),
    total_costo numeric(10,2),
    dolar numeric(10,2),
    pesos numeric(10,2)
);


ALTER TABLE public.factura OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 263895)
-- Name: facturas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.facturas (
    id integer NOT NULL,
    servicio integer NOT NULL,
    dni integer NOT NULL,
    iva numeric(10,2) NOT NULL,
    total numeric(10,2) NOT NULL,
    dolar numeric(10,2) NOT NULL
);


ALTER TABLE public.facturas OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 263894)
-- Name: facturas_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.facturas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.facturas_id_seq OWNER TO postgres;

--
-- TOC entry 4975 (class 0 OID 0)
-- Dependencies: 230
-- Name: facturas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.facturas_id_seq OWNED BY public.facturas.id;


--
-- TOC entry 222 (class 1259 OID 238914)
-- Name: mantenimiento; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mantenimiento (
    fecha_servicio timestamp without time zone NOT NULL,
    matricula smallint NOT NULL,
    id_servicio integer NOT NULL,
    id_mecanico integer NOT NULL,
    dni integer NOT NULL,
    descripcion character varying
);


ALTER TABLE public.mantenimiento OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 238872)
-- Name: mecanico; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mecanico (
    id_mecanico integer NOT NULL,
    mec_nombre character varying(50),
    apellido_pat character varying(50),
    apellido_mat character varying(50),
    mec_telefono character(10),
    email character varying(75),
    disponible boolean,
    fecha_nac date
);


ALTER TABLE public.mecanico OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 238894)
-- Name: repuesto; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.repuesto (
    id_repuesto integer NOT NULL,
    nomb_rep character varying(30),
    existencia smallint NOT NULL,
    duracion_traspaso timestamp without time zone
);


ALTER TABLE public.repuesto OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 238941)
-- Name: requerimiento; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.requerimiento (
    id_repuesto smallint NOT NULL,
    id_servicio integer NOT NULL,
    fecha_entrega timestamp without time zone,
    fecha_llegada timestamp without time zone,
    peticion character varying
);


ALTER TABLE public.requerimiento OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 238887)
-- Name: servicios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.servicios (
    id_servicio integer NOT NULL,
    tiempo_servicio timestamp without time zone,
    mano_de_obra numeric(10,2),
    rol character varying(25),
    descripcion character varying,
    id_mecanico integer,
    matricula integer,
    id_repuesto integer,
    cant integer DEFAULT 0
);


ALTER TABLE public.servicios OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 238968)
-- Name: tel_clientes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tel_clientes (
    dni integer NOT NULL,
    cli_telefono character(10) NOT NULL
);


ALTER TABLE public.tel_clientes OWNER TO postgres;

--
-- TOC entry 216 (class 1259 OID 238862)
-- Name: vehiculos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vehiculos (
    matricula smallint NOT NULL,
    dni integer NOT NULL,
    modelo character(20),
    anio character(4),
    color character(10)
);


ALTER TABLE public.vehiculos OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 239048)
-- Name: vw_clientes_vehiculos; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vw_clientes_vehiculos AS
 SELECT c.dni,
    c.cli_nombre_completo,
    v.matricula,
    v.modelo,
    v.anio,
    v.color
   FROM (public.clientes c
     JOIN public.vehiculos v ON ((c.dni = v.dni)));


ALTER VIEW public.vw_clientes_vehiculos OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 239057)
-- Name: vw_facturacion; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vw_facturacion AS
 SELECT f.id_factura,
    c.cli_nombre_completo,
    f.total_costo,
    f.iva,
    f.pesos,
    f.dolar
   FROM (public.factura f
     JOIN public.clientes c ON ((f.dni = c.dni)));


ALTER VIEW public.vw_facturacion OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 239052)
-- Name: vw_mantenimientos; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vw_mantenimientos AS
 SELECT m.fecha_servicio,
    c.cli_nombre_completo,
    v.modelo,
    s.descripcion AS servicio,
    mec.mec_nombre
   FROM ((((public.mantenimiento m
     JOIN public.clientes c ON ((m.dni = c.dni)))
     JOIN public.vehiculos v ON ((m.matricula = v.matricula)))
     JOIN public.servicios s ON ((m.id_servicio = s.id_servicio)))
     JOIN public.mecanico mec ON ((m.id_mecanico = mec.id_mecanico)));


ALTER VIEW public.vw_mantenimientos OWNER TO postgres;

--
-- TOC entry 4748 (class 2604 OID 238962)
-- Name: bitacora id_bitacora; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bitacora ALTER COLUMN id_bitacora SET DEFAULT nextval('public.bitacora_id_bitacora_seq'::regclass);


--
-- TOC entry 4749 (class 2604 OID 263898)
-- Name: facturas id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas ALTER COLUMN id SET DEFAULT nextval('public.facturas_id_seq'::regclass);


--
-- TOC entry 4958 (class 0 OID 238959)
-- Dependencies: 225
-- Data for Name: bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.bitacora (id_bitacora, tabla_afectada, operacion, usuario, fecha_modificacion, consulta_realizada) FROM stdin;
1	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
2	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
3	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
4	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
5	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
6	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
7	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
44	mecanico	INSERT	admin_taller	2026-05-23 11:46:50.042281	INSERT INTO Mecanico VALUES (1,'Roberto','Garcia','Lopez','6562221111','roberto@mail.com',TRUE,'1985-05-10'), (2,'Eduardo','Mendez','Torres','6562221112','eduardo@mail.com',TRUE,'1990-08-15'), (3,'Sergio','Castillo','Vega','6562221113','sergio@mail.com',FALSE,'1988-03-22'), (4,'Alberto','Rios','Navarro','6562221114','alberto@mail.com',TRUE,'1992-11-05'), (5,'Manuel','Cruz','Silva','6562221115','manuel@mail.com',TRUE,'1987-01-18');
8	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
9	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
10	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
11	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
12	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
13	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
14	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
45	mecanico	INSERT	admin_taller	2026-05-23 11:46:50.042281	INSERT INTO Mecanico VALUES (1,'Roberto','Garcia','Lopez','6562221111','roberto@mail.com',TRUE,'1985-05-10'), (2,'Eduardo','Mendez','Torres','6562221112','eduardo@mail.com',TRUE,'1990-08-15'), (3,'Sergio','Castillo','Vega','6562221113','sergio@mail.com',FALSE,'1988-03-22'), (4,'Alberto','Rios','Navarro','6562221114','alberto@mail.com',TRUE,'1992-11-05'), (5,'Manuel','Cruz','Silva','6562221115','manuel@mail.com',TRUE,'1987-01-18');
15	clientes	INSERT	admin_taller	2026-05-23 11:46:50.022332	INSERT INTO Clientes VALUES (1001,'Juan Carlos','Perez','Lopez','Av. Reforma','101','32000'), (1002,'Maria Elena','Gomez','Diaz','Calle Norte','102','32001'), (1003,'Luis Fernando','Ramirez','Torres','Av. Juarez','103','32002'), (1004,'Ana Sofia','Martinez','Cruz','Calle Sur','104','32003'), (1005,'Pedro Antonio','Hernandez','Ruiz','Av. Tecnologico','105','32004'), (1006,'Laura Patricia','Flores','Mendez','Calle 5','106','32005'), (1007,'Carlos Alberto','Sanchez','Vega','Av. Central','107','32006'), (1008,'Daniela','Castro','Nava','Calle 6','108','32007'), (1009,'Ricardo','Ortega','Campos','Av. Americas','109','32008'), (1010,'Fernanda','Morales','Silva','Calle 7','110','32009'), (1011,'Miguel Angel','Rojas','Pineda','Av. Lincoln','111','32010'), (1012,'Patricia','Navarro','Luna','Calle 8','112','32011'), (1013,'Jorge','Salazar','Mora','Av. Del Valle','113','32012'), (1014,'Andrea','Guerrero','Ibarra','Calle 9','114','32013'), (1015,'Oscar','Delgado','Reyes','Av. Universidad','115','32014');
16	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
17	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
18	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
19	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
20	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
21	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
22	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
23	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
24	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
25	tel_clientes	INSERT	admin_taller	2026-05-23 11:46:50.033328	INSERT INTO Tel_Clientes VALUES (1001,'6561111111'), (1002,'6561111112'), (1003,'6561111113'), (1004,'6561111114'), (1005,'6561111115'), (1006,'6561111116'), (1007,'6561111117'), (1008,'6561111118'), (1009,'6561111119'), (1010,'6561111120');
26	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
27	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
28	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
29	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
30	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
110	factura	INSERT	recepcion	2026-05-23 12:52:42.512205	INSERT INTO Factura VALUES\r\n(7001,2001,120.00,1500.00,17.20,25800.00),\r\n(7002,2002,100.00,1300.00,17.20,22360.00);
111	factura	INSERT	recepcion	2026-05-23 12:52:42.512205	INSERT INTO Factura VALUES\r\n(7001,2001,120.00,1500.00,17.20,25800.00),\r\n(7002,2002,100.00,1300.00,17.20,22360.00);
31	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
32	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
33	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
34	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
35	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
36	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
37	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
38	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
39	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
40	vehiculos	INSERT	admin_taller	2026-05-23 11:46:50.037248	INSERT INTO Vehiculos VALUES (2001,1001,'Sentra','2020','Rojo'), (2002,1002,'Civic','2019','Azul'), (2003,1003,'Corolla','2021','Blanco'), (2004,1004,'Mustang','2018','Negro'), (2005,1005,'Jetta','2022','Gris'), (2006,1006,'Versa','2020','Rojo'), (2007,1007,'Accord','2019','Plata'), (2008,1008,'Camry','2021','Negro'), (2009,1009,'Altima','2017','Azul'), (2010,1010,'Focus','2018','Blanco'), (2011,1011,'Fusion','2022','Rojo'), (2012,1012,'Malibu','2020','Gris'), (2013,1013,'Impala','2019','Negro'), (2014,1014,'Prius','2021','Verde'), (2015,1015,'Mazda3','2023','Blanco');
41	mecanico	INSERT	admin_taller	2026-05-23 11:46:50.042281	INSERT INTO Mecanico VALUES (1,'Roberto','Garcia','Lopez','6562221111','roberto@mail.com',TRUE,'1985-05-10'), (2,'Eduardo','Mendez','Torres','6562221112','eduardo@mail.com',TRUE,'1990-08-15'), (3,'Sergio','Castillo','Vega','6562221113','sergio@mail.com',FALSE,'1988-03-22'), (4,'Alberto','Rios','Navarro','6562221114','alberto@mail.com',TRUE,'1992-11-05'), (5,'Manuel','Cruz','Silva','6562221115','manuel@mail.com',TRUE,'1987-01-18');
42	mecanico	INSERT	admin_taller	2026-05-23 11:46:50.042281	INSERT INTO Mecanico VALUES (1,'Roberto','Garcia','Lopez','6562221111','roberto@mail.com',TRUE,'1985-05-10'), (2,'Eduardo','Mendez','Torres','6562221112','eduardo@mail.com',TRUE,'1990-08-15'), (3,'Sergio','Castillo','Vega','6562221113','sergio@mail.com',FALSE,'1988-03-22'), (4,'Alberto','Rios','Navarro','6562221114','alberto@mail.com',TRUE,'1992-11-05'), (5,'Manuel','Cruz','Silva','6562221115','manuel@mail.com',TRUE,'1987-01-18');
43	mecanico	INSERT	admin_taller	2026-05-23 11:46:50.042281	INSERT INTO Mecanico VALUES (1,'Roberto','Garcia','Lopez','6562221111','roberto@mail.com',TRUE,'1985-05-10'), (2,'Eduardo','Mendez','Torres','6562221112','eduardo@mail.com',TRUE,'1990-08-15'), (3,'Sergio','Castillo','Vega','6562221113','sergio@mail.com',FALSE,'1988-03-22'), (4,'Alberto','Rios','Navarro','6562221114','alberto@mail.com',TRUE,'1992-11-05'), (5,'Manuel','Cruz','Silva','6562221115','manuel@mail.com',TRUE,'1987-01-18');
46	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
47	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
48	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
49	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
50	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
51	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
52	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
53	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
54	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
55	factura	INSERT	admin_taller	2026-05-23 11:46:50.047377	INSERT INTO Factura VALUES (3001,1001,120.50,1500.00,17.20,25800.00), (3002,1002,100.00,1200.00,17.20,20640.00), (3003,1003,80.00,950.00,17.20,16340.00), (3004,1004,140.00,1800.00,17.20,30960.00), (3005,1005,95.00,1100.00,17.20,18920.00), (3006,1006,130.00,1700.00,17.20,29240.00), (3007,1007,110.00,1400.00,17.20,24080.00), (3008,1008,90.00,1000.00,17.20,17200.00), (3009,1009,150.00,2000.00,17.20,34400.00), (3010,1010,105.00,1300.00,17.20,22360.00);
56	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
57	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
58	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
113	servicios	UPDATE	postgres	2026-12-06 22:45:57.673702	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
116	servicios	UPDATE	postgres	2026-12-06 22:47:06.083463	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
59	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
60	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
61	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
62	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
63	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
64	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
65	servicios	INSERT	admin_taller	2026-05-23 11:46:50.053828	INSERT INTO Servicios VALUES (4001,'2026-01-10 10:00:00',500.00,'Mantenimiento','Cambio de aceite'), (4002,'2026-01-11 11:00:00',800.00,'Reparacion','Cambio de frenos'), (4003,'2026-01-12 09:30:00',650.00,'Diagnostico','Revision general'), (4004,'2026-01-13 14:00:00',900.00,'Mantenimiento','Afinacion'), (4005,'2026-01-14 15:30:00',1200.00,'Reparacion','Cambio de transmision'), (4006,'2026-01-15 08:00:00',700.00,'Mantenimiento','Rotacion de llantas'), (4007,'2026-01-16 13:00:00',400.00,'Diagnostico','Escaneo electronico'), (4008,'2026-01-17 12:00:00',950.00,'Reparacion','Cambio de suspension'), (4009,'2026-01-18 16:00:00',1100.00,'Mantenimiento','Cambio de bateria'), (4010,'2026-01-19 10:30:00',600.00,'Diagnostico','Revision de motor');
66	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
67	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
68	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
69	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
70	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
71	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
72	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
73	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
74	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
75	repuesto	INSERT	admin_taller	2026-05-23 11:46:50.058395	INSERT INTO Repuesto VALUES (5001,'Filtro Aceite',50,'2026-01-20 08:00:00'), (5002,'Pastillas Freno',30,'2026-01-21 09:00:00'), (5003,'Bujias',100,'2026-01-22 10:00:00'), (5004,'Bateria',20,'2026-01-23 11:00:00'), (5005,'Amortiguador',15,'2026-01-24 12:00:00'), (5006,'Radiador',10,'2026-01-25 13:00:00'), (5007,'Filtro Aire',40,'2026-01-26 14:00:00'), (5008,'Aceite Motor',60,'2026-01-27 15:00:00'), (5009,'Clutch',12,'2026-01-28 16:00:00'), (5010,'Alternador',8,'2026-01-29 17:00:00');
76	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
77	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
78	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
79	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
80	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
81	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
82	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
83	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
84	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
85	detalle	INSERT	admin_taller	2026-05-23 11:46:50.062042	INSERT INTO Detalle VALUES (3001,4001,2,250.00), (3002,4002,1,800.00), (3003,4003,3,216.00), (3004,4004,2,450.00), (3005,4005,1,1200.00), (3006,4006,4,175.00), (3007,4007,2,200.00), (3008,4008,1,950.00), (3009,4009,2,550.00), (3010,4010,3,200.00);
86	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
114	servicios	UPDATE	postgres	2026-12-06 22:46:45.849731	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
117	servicios	UPDATE	postgres	2026-12-06 22:47:08.358465	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
119	servicios	UPDATE	postgres	2026-12-06 22:47:44.468882	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
87	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
88	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
89	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
90	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
91	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
92	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
93	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
94	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
95	mantenimiento	INSERT	admin_taller	2026-05-23 11:46:50.066965	INSERT INTO Mantenimiento VALUES ('2026-02-01 09:00:00',2001,4001,1,1001,'Cambio de aceite'), ('2026-02-02 10:00:00',2002,4002,2,1002,'Cambio de frenos'), ('2026-02-03 11:00:00',2003,4003,3,1003,'Diagnostico general'), ('2026-02-04 12:00:00',2004,4004,4,1004,'Afinacion completa'), ('2026-02-05 13:00:00',2005,4005,5,1005,'Cambio transmision'), ('2026-02-06 14:00:00',2006,4006,1,1006,'Rotacion llantas'), ('2026-02-07 15:00:00',2007,4007,2,1007,'Escaneo electronico'), ('2026-02-08 16:00:00',2008,4008,3,1008,'Cambio suspension'), ('2026-02-09 17:00:00',2009,4009,4,1009,'Cambio bateria'), ('2026-02-10 18:00:00',2010,4010,5,1010,'Revision motor');
96	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
115	servicios	UPDATE	postgres	2026-12-06 22:46:52.32059	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
118	servicios	UPDATE	postgres	2026-12-06 22:47:15.058197	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
120	vehiculos	INSERT	postgres	2026-12-07 01:03:11.610039	INSERT INTO vehiculos (matricula, dni, modelo, anio, color) VALUES ($1::INTEGER, $2::INTEGER, $3::VARCHAR, $4::VARCHAR, $5::VARCHAR)
97	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
98	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
99	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
100	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
101	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
102	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
103	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
104	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
105	requerimiento	INSERT	admin_taller	2026-05-23 11:46:50.072258	INSERT INTO Requerimiento VALUES (5001,4001,'2026-03-01 09:00:00','2026-03-02 09:00:00','Urgente'), (5002,4002,'2026-03-01 10:00:00','2026-03-02 10:00:00','Normal'), (5003,4003,'2026-03-01 11:00:00','2026-03-02 11:00:00','Urgente'), (5004,4004,'2026-03-01 12:00:00','2026-03-02 12:00:00','Normal'), (5005,4005,'2026-03-01 13:00:00','2026-03-02 13:00:00','Importante'), (5006,4006,'2026-03-01 14:00:00','2026-03-02 14:00:00','Urgente'), (5007,4007,'2026-03-01 15:00:00','2026-03-02 15:00:00','Normal'), (5008,4008,'2026-03-01 16:00:00','2026-03-02 16:00:00','Importante'), (5009,4009,'2026-03-01 17:00:00','2026-03-02 17:00:00','Urgente'), (5010,4010,'2026-03-01 18:00:00','2026-03-02 18:00:00','Normal');
106	clientes	INSERT	recepcion	2026-05-23 12:52:42.439256	INSERT INTO Clientes VALUES\r\n(2001,'Mario Lopez','Garcia','Perez','Av. Norte','201','32500'),\r\n(2002,'Sandra Ruiz','Mendoza','Lopez','Calle Sol','202','32501');
107	clientes	INSERT	recepcion	2026-05-23 12:52:42.439256	INSERT INTO Clientes VALUES\r\n(2001,'Mario Lopez','Garcia','Perez','Av. Norte','201','32500'),\r\n(2002,'Sandra Ruiz','Mendoza','Lopez','Calle Sol','202','32501');
108	vehiculos	INSERT	recepcion	2026-05-23 12:52:42.506478	INSERT INTO Vehiculos VALUES\r\n(6001,2001,'Sentra','2022','Rojo'),\r\n(6002,2002,'Corolla','2023','Azul');
109	vehiculos	INSERT	recepcion	2026-05-23 12:52:42.506478	INSERT INTO Vehiculos VALUES\r\n(6001,2001,'Sentra','2022','Rojo'),\r\n(6002,2002,'Corolla','2023','Azul');
112	servicios	UPDATE	postgres	2026-12-06 22:45:42.924805	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
121	servicios	INSERT	postgres	2026-12-07 01:10:19.14196	INSERT INTO servicios (id_servicio, tiempo_servicio, mano_de_obra, rol, descripcion) VALUES ($1::INTEGER, $2::TIMESTAMP WITHOUT TIME ZONE, $3, $4::VARCHAR, $5::VARCHAR)
122	servicios	INSERT	postgres	2026-12-07 01:16:20.91787	INSERT INTO servicios (id_servicio, tiempo_servicio, mano_de_obra, rol, descripcion) VALUES ($1::INTEGER, $2::TIMESTAMP WITHOUT TIME ZONE, $3, $4::VARCHAR, $5::VARCHAR)
123	servicios	UPDATE	postgres	2026-12-07 01:16:27.821766	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
124	clientes	INSERT	postgres	2026-12-08 13:27:03.40558	INSERT INTO clientes (dni, cli_nombre_completo, apellido_paterno, apellido_materno, calle, numero, codigo_postal) VALUES ($1::INTEGER, $2::VARCHAR, $3::VARCHAR, $4::VARCHAR, $5::VARCHAR, $6::VARCHAR, $7::VARCHAR)
125	vehiculos	INSERT	postgres	2026-12-08 13:37:19.658291	INSERT INTO vehiculos (matricula, dni, modelo, anio, color) VALUES ($1::INTEGER, $2::INTEGER, $3::VARCHAR, $4::VARCHAR, $5::VARCHAR)
126	servicios	INSERT	postgres	2026-12-08 13:43:39.568594	INSERT INTO servicios (id_servicio, tiempo_servicio, mano_de_obra, rol, descripcion) VALUES ($1::INTEGER, $2::TIMESTAMP WITHOUT TIME ZONE, $3, $4::VARCHAR, $5::VARCHAR)
127	servicios	UPDATE	postgres	2026-12-08 13:45:24.815332	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
128	servicios	UPDATE	postgres	2026-12-08 13:45:40.05179	UPDATE servicios SET rol=$1::VARCHAR WHERE servicios.id_servicio = $2::INTEGER
129	servicios	UPDATE	postgres	2026-12-08 13:57:34.738175	UPDATE servicios SET tiempo_servicio=$1::TIMESTAMP WITHOUT TIME ZONE WHERE servicios.id_servicio = $2::INTEGER
130	servicios	UPDATE	postgres	2026-12-08 14:09:14.105629	UPDATE servicios SET id_mecanico=$1::INTEGER, matricula=$2::INTEGER WHERE servicios.id_servicio = $3::INTEGER
131	servicios	UPDATE	postgres	2026-12-08 14:18:55.605219	UPDATE servicios SET id_repuesto=$1::INTEGER, cant=$2::INTEGER WHERE servicios.id_servicio = $3::INTEGER
\.


--
-- TOC entry 4948 (class 0 OID 238857)
-- Dependencies: 215
-- Data for Name: clientes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.clientes (dni, cli_nombre_completo, apellido_paterno, apellido_materno, calle, numero, codigo_postal) FROM stdin;
1001	Juan Carlos	Perez	Lopez	Av. Reforma	101  	32000
1002	Maria Elena	Gomez	Diaz	Calle Norte	102  	32001
1003	Luis Fernando	Ramirez	Torres	Av. Juarez	103  	32002
1004	Ana Sofia	Martinez	Cruz	Calle Sur	104  	32003
1005	Pedro Antonio	Hernandez	Ruiz	Av. Tecnologico	105  	32004
1006	Laura Patricia	Flores	Mendez	Calle 5	106  	32005
1007	Carlos Alberto	Sanchez	Vega	Av. Central	107  	32006
1008	Daniela	Castro	Nava	Calle 6	108  	32007
1009	Ricardo	Ortega	Campos	Av. Americas	109  	32008
1010	Fernanda	Morales	Silva	Calle 7	110  	32009
1011	Miguel Angel	Rojas	Pineda	Av. Lincoln	111  	32010
1012	Patricia	Navarro	Luna	Calle 8	112  	32011
1013	Jorge	Salazar	Mora	Av. Del Valle	113  	32012
1014	Andrea	Guerrero	Ibarra	Calle 9	114  	32013
1015	Oscar	Delgado	Reyes	Av. Universidad	115  	32014
2001	Mario Lopez	Garcia	Perez	Av. Norte	201  	32500
2002	Sandra Ruiz	Mendoza	Lopez	Calle Sol	202  	32501
100	Jorge Arturo	Limón	Martínez	Calle Hermanos Escobar 	1930 	32030
\.


--
-- TOC entry 4954 (class 0 OID 238899)
-- Dependencies: 221
-- Data for Name: detalle; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.detalle (id_factura, id_servicio, cantidad, precio_venta) FROM stdin;
3001	4001	2	250.00
3002	4002	1	800.00
3003	4003	3	216.00
3004	4004	2	450.00
3005	4005	1	1200.00
3006	4006	4	175.00
3007	4007	2	200.00
3008	4008	1	950.00
3009	4009	2	550.00
3010	4010	3	200.00
\.


--
-- TOC entry 4951 (class 0 OID 238877)
-- Dependencies: 218
-- Data for Name: factura; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.factura (id_factura, dni, iva, total_costo, dolar, pesos) FROM stdin;
3001	1001	120.50	1500.00	17.20	25800.00
3002	1002	100.00	1200.00	17.20	20640.00
3003	1003	80.00	950.00	17.20	16340.00
3004	1004	140.00	1800.00	17.20	30960.00
3005	1005	95.00	1100.00	17.20	18920.00
3006	1006	130.00	1700.00	17.20	29240.00
3007	1007	110.00	1400.00	17.20	24080.00
3008	1008	90.00	1000.00	17.20	17200.00
3009	1009	150.00	2000.00	17.20	34400.00
3010	1010	105.00	1300.00	17.20	22360.00
7001	2001	120.00	1500.00	17.20	25800.00
7002	2002	100.00	1300.00	17.20	22360.00
\.


--
-- TOC entry 4961 (class 0 OID 263895)
-- Dependencies: 231
-- Data for Name: facturas; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.facturas (id, servicio, dni, iva, total, dolar) FROM stdin;
1	4007	1015	64.00	464.00	26.51
2	4013	100	56.00	406.00	2537.50
\.


--
-- TOC entry 4955 (class 0 OID 238914)
-- Dependencies: 222
-- Data for Name: mantenimiento; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mantenimiento (fecha_servicio, matricula, id_servicio, id_mecanico, dni, descripcion) FROM stdin;
2026-02-01 09:00:00	2001	4001	1	1001	Cambio de aceite
2026-02-02 10:00:00	2002	4002	2	1002	Cambio de frenos
2026-02-03 11:00:00	2003	4003	3	1003	Diagnostico general
2026-02-04 12:00:00	2004	4004	4	1004	Afinacion completa
2026-02-05 13:00:00	2005	4005	5	1005	Cambio transmision
2026-02-06 14:00:00	2006	4006	1	1006	Rotacion llantas
2026-02-07 15:00:00	2007	4007	2	1007	Escaneo electronico
2026-02-08 16:00:00	2008	4008	3	1008	Cambio suspension
2026-02-09 17:00:00	2009	4009	4	1009	Cambio bateria
2026-02-10 18:00:00	2010	4010	5	1010	Revision motor
\.


--
-- TOC entry 4950 (class 0 OID 238872)
-- Dependencies: 217
-- Data for Name: mecanico; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mecanico (id_mecanico, mec_nombre, apellido_pat, apellido_mat, mec_telefono, email, disponible, fecha_nac) FROM stdin;
1	Roberto	Garcia	Lopez	6562221111	roberto@mail.com	t	1985-05-10
2	Eduardo	Mendez	Torres	6562221112	eduardo@mail.com	t	1990-08-15
3	Sergio	Castillo	Vega	6562221113	sergio@mail.com	f	1988-03-22
4	Alberto	Rios	Navarro	6562221114	alberto@mail.com	t	1992-11-05
5	Manuel	Cruz	Silva	6562221115	manuel@mail.com	t	1987-01-18
\.


--
-- TOC entry 4953 (class 0 OID 238894)
-- Dependencies: 220
-- Data for Name: repuesto; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.repuesto (id_repuesto, nomb_rep, existencia, duracion_traspaso) FROM stdin;
5001	Filtro Aceite	50	2026-01-20 08:00:00
5002	Pastillas Freno	30	2026-01-21 09:00:00
5003	Bujias	100	2026-01-22 10:00:00
5004	Bateria	20	2026-01-23 11:00:00
5005	Amortiguador	15	2026-01-24 12:00:00
5006	Radiador	10	2026-01-25 13:00:00
5007	Filtro Aire	40	2026-01-26 14:00:00
5008	Aceite Motor	60	2026-01-27 15:00:00
5009	Clutch	12	2026-01-28 16:00:00
5010	Alternador	8	2026-01-29 17:00:00
\.


--
-- TOC entry 4956 (class 0 OID 238941)
-- Dependencies: 223
-- Data for Name: requerimiento; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.requerimiento (id_repuesto, id_servicio, fecha_entrega, fecha_llegada, peticion) FROM stdin;
5001	4001	2026-03-01 09:00:00	2026-03-02 09:00:00	Urgente
5002	4002	2026-03-01 10:00:00	2026-03-02 10:00:00	Normal
5003	4003	2026-03-01 11:00:00	2026-03-02 11:00:00	Urgente
5004	4004	2026-03-01 12:00:00	2026-03-02 12:00:00	Normal
5005	4005	2026-03-01 13:00:00	2026-03-02 13:00:00	Importante
5006	4006	2026-03-01 14:00:00	2026-03-02 14:00:00	Urgente
5007	4007	2026-03-01 15:00:00	2026-03-02 15:00:00	Normal
5008	4008	2026-03-01 16:00:00	2026-03-02 16:00:00	Importante
5009	4009	2026-03-01 17:00:00	2026-03-02 17:00:00	Urgente
5010	4010	2026-03-01 18:00:00	2026-03-02 18:00:00	Normal
\.


--
-- TOC entry 4952 (class 0 OID 238887)
-- Dependencies: 219
-- Data for Name: servicios; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.servicios (id_servicio, tiempo_servicio, mano_de_obra, rol, descripcion, id_mecanico, matricula, id_repuesto, cant) FROM stdin;
4007	2026-01-16 13:00:00	400.00	Diagnostico	Escaneo electronico	\N	\N	\N	0
4008	2026-01-17 12:00:00	950.00	Reparacion	Cambio de suspension	\N	\N	\N	0
4009	2026-01-18 16:00:00	1100.00	Mantenimiento	Cambio de bateria	\N	\N	\N	0
4010	2026-01-19 10:30:00	600.00	Diagnostico	Revision de motor	\N	\N	\N	0
4002	2026-01-11 11:00:00	800.00	En proceso	Cambio de frenos	\N	\N	\N	0
4003	2026-01-12 09:30:00	650.00	En proceso	Revision general	\N	\N	\N	0
4004	2026-01-13 14:00:00	900.00	Terminado	Afinacion	\N	\N	\N	0
4005	2026-01-14 15:30:00	1200.00	En proceso	Cambio de transmision	\N	\N	\N	0
4006	2026-01-15 08:00:00	700.00	En proceso	Rotacion de llantas	\N	\N	\N	0
4001	2026-01-10 10:00:00	500.00	En proceso	Cambio de aceite	\N	\N	\N	0
4012	2026-12-07 00:16:20.928072	700.00	Terminado	Cambio de Filtro de Aceite	\N	\N	\N	0
4011	2026-12-07 00:10:19.159517	700.00	Terminado	Cambio de filtro de Aceite	\N	\N	\N	0
4013	2026-12-08 00:00:00	350.00	Terminado	Cambio de Aceite de Motor	4	101	5008	1
\.


--
-- TOC entry 4959 (class 0 OID 238968)
-- Dependencies: 226
-- Data for Name: tel_clientes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tel_clientes (dni, cli_telefono) FROM stdin;
1001	6561111111
1002	6561111112
1003	6561111113
1004	6561111114
1005	6561111115
1006	6561111116
1007	6561111117
1008	6561111118
1009	6561111119
1010	6561111120
\.


--
-- TOC entry 4949 (class 0 OID 238862)
-- Dependencies: 216
-- Data for Name: vehiculos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vehiculos (matricula, dni, modelo, anio, color) FROM stdin;
2001	1001	Sentra              	2020	Rojo      
2002	1002	Civic               	2019	Azul      
2003	1003	Corolla             	2021	Blanco    
2004	1004	Mustang             	2018	Negro     
2005	1005	Jetta               	2022	Gris      
2006	1006	Versa               	2020	Rojo      
2007	1007	Accord              	2019	Plata     
2008	1008	Camry               	2021	Negro     
2009	1009	Altima              	2017	Azul      
2010	1010	Focus               	2018	Blanco    
2011	1011	Fusion              	2022	Rojo      
2012	1012	Malibu              	2020	Gris      
2013	1013	Impala              	2019	Negro     
2014	1014	Prius               	2021	Verde     
2015	1015	Mazda3              	2023	Blanco    
6001	2001	Sentra              	2022	Rojo      
6002	2002	Corolla             	2023	Azul      
24012	1015	Civic               	2018	\N
101	100	Elantra             	2021	Azul      
\.


--
-- TOC entry 4986 (class 0 OID 0)
-- Dependencies: 224
-- Name: bitacora_id_bitacora_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.bitacora_id_bitacora_seq', 131, true);


--
-- TOC entry 4987 (class 0 OID 0)
-- Dependencies: 230
-- Name: facturas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.facturas_id_seq', 2, true);


--
-- TOC entry 4769 (class 2606 OID 238966)
-- Name: bitacora bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bitacora
    ADD CONSTRAINT bitacora_pkey PRIMARY KEY (id_bitacora);


--
-- TOC entry 4773 (class 2606 OID 263900)
-- Name: facturas facturas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas
    ADD CONSTRAINT facturas_pkey PRIMARY KEY (id);


--
-- TOC entry 4775 (class 2606 OID 263902)
-- Name: facturas facturas_servicio_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas
    ADD CONSTRAINT facturas_servicio_key UNIQUE (servicio);


--
-- TOC entry 4751 (class 2606 OID 238861)
-- Name: clientes pk_clientes; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clientes
    ADD CONSTRAINT pk_clientes PRIMARY KEY (dni);


--
-- TOC entry 4763 (class 2606 OID 238903)
-- Name: detalle pk_detalle; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle
    ADD CONSTRAINT pk_detalle PRIMARY KEY (id_factura, id_servicio);


--
-- TOC entry 4757 (class 2606 OID 238881)
-- Name: factura pk_factura; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.factura
    ADD CONSTRAINT pk_factura PRIMARY KEY (id_factura);


--
-- TOC entry 4765 (class 2606 OID 238920)
-- Name: mantenimiento pk_mantenimiento; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mantenimiento
    ADD CONSTRAINT pk_mantenimiento PRIMARY KEY (fecha_servicio, matricula, id_servicio, id_mecanico, dni);


--
-- TOC entry 4755 (class 2606 OID 238876)
-- Name: mecanico pk_mecanico; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mecanico
    ADD CONSTRAINT pk_mecanico PRIMARY KEY (id_mecanico);


--
-- TOC entry 4761 (class 2606 OID 238898)
-- Name: repuesto pk_repuesto; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.repuesto
    ADD CONSTRAINT pk_repuesto PRIMARY KEY (id_repuesto);


--
-- TOC entry 4767 (class 2606 OID 238947)
-- Name: requerimiento pk_requerimiento; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.requerimiento
    ADD CONSTRAINT pk_requerimiento PRIMARY KEY (id_repuesto, id_servicio);


--
-- TOC entry 4759 (class 2606 OID 238893)
-- Name: servicios pk_servicios; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicios
    ADD CONSTRAINT pk_servicios PRIMARY KEY (id_servicio);


--
-- TOC entry 4771 (class 2606 OID 238972)
-- Name: tel_clientes pk_tel_clientes; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tel_clientes
    ADD CONSTRAINT pk_tel_clientes PRIMARY KEY (dni, cli_telefono);


--
-- TOC entry 4753 (class 2606 OID 238866)
-- Name: vehiculos pk_vehiculos; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehiculos
    ADD CONSTRAINT pk_vehiculos PRIMARY KEY (matricula);


--
-- TOC entry 4792 (class 2620 OID 238980)
-- Name: clientes trg_clientes; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_clientes AFTER INSERT OR DELETE OR UPDATE ON public.clientes FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4798 (class 2620 OID 238987)
-- Name: detalle trg_detalle; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_detalle AFTER INSERT OR DELETE OR UPDATE ON public.detalle FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4795 (class 2620 OID 238984)
-- Name: factura trg_factura; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_factura AFTER INSERT OR DELETE OR UPDATE ON public.factura FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4799 (class 2620 OID 238988)
-- Name: mantenimiento trg_mantenimiento; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_mantenimiento AFTER INSERT OR DELETE OR UPDATE ON public.mantenimiento FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4794 (class 2620 OID 238983)
-- Name: mecanico trg_mecanico; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_mecanico AFTER INSERT OR DELETE OR UPDATE ON public.mecanico FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4797 (class 2620 OID 238986)
-- Name: repuesto trg_repuesto; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_repuesto AFTER INSERT OR DELETE OR UPDATE ON public.repuesto FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4800 (class 2620 OID 238989)
-- Name: requerimiento trg_requerimiento; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_requerimiento AFTER INSERT OR DELETE OR UPDATE ON public.requerimiento FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4796 (class 2620 OID 238985)
-- Name: servicios trg_servicios; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_servicios AFTER INSERT OR DELETE OR UPDATE ON public.servicios FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4801 (class 2620 OID 238981)
-- Name: tel_clientes trg_tel_clientes; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_tel_clientes AFTER INSERT OR DELETE OR UPDATE ON public.tel_clientes FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4793 (class 2620 OID 238982)
-- Name: vehiculos trg_vehiculos; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_vehiculos AFTER INSERT OR DELETE OR UPDATE ON public.vehiculos FOR EACH ROW EXECUTE FUNCTION public.registrar_bitacora();


--
-- TOC entry 4790 (class 2606 OID 263908)
-- Name: facturas facturas_dni_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas
    ADD CONSTRAINT facturas_dni_fkey FOREIGN KEY (dni) REFERENCES public.clientes(dni);


--
-- TOC entry 4791 (class 2606 OID 263903)
-- Name: facturas facturas_servicio_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas
    ADD CONSTRAINT facturas_servicio_fkey FOREIGN KEY (servicio) REFERENCES public.servicios(id_servicio);


--
-- TOC entry 4781 (class 2606 OID 238904)
-- Name: detalle fk_det_factura; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle
    ADD CONSTRAINT fk_det_factura FOREIGN KEY (id_factura) REFERENCES public.factura(id_factura);


--
-- TOC entry 4782 (class 2606 OID 238909)
-- Name: detalle fk_det_servicio; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle
    ADD CONSTRAINT fk_det_servicio FOREIGN KEY (id_servicio) REFERENCES public.servicios(id_servicio);


--
-- TOC entry 4777 (class 2606 OID 238882)
-- Name: factura fk_factura; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.factura
    ADD CONSTRAINT fk_factura FOREIGN KEY (dni) REFERENCES public.clientes(dni);


--
-- TOC entry 4783 (class 2606 OID 238936)
-- Name: mantenimiento fk_man_clientes; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mantenimiento
    ADD CONSTRAINT fk_man_clientes FOREIGN KEY (dni) REFERENCES public.clientes(dni);


--
-- TOC entry 4784 (class 2606 OID 238931)
-- Name: mantenimiento fk_man_mecanico; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mantenimiento
    ADD CONSTRAINT fk_man_mecanico FOREIGN KEY (id_mecanico) REFERENCES public.mecanico(id_mecanico);


--
-- TOC entry 4785 (class 2606 OID 238926)
-- Name: mantenimiento fk_man_servicio; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mantenimiento
    ADD CONSTRAINT fk_man_servicio FOREIGN KEY (id_servicio) REFERENCES public.servicios(id_servicio);


--
-- TOC entry 4786 (class 2606 OID 238921)
-- Name: mantenimiento fk_man_vehiculo; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mantenimiento
    ADD CONSTRAINT fk_man_vehiculo FOREIGN KEY (matricula) REFERENCES public.vehiculos(matricula);


--
-- TOC entry 4787 (class 2606 OID 238948)
-- Name: requerimiento fk_req_repuesto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.requerimiento
    ADD CONSTRAINT fk_req_repuesto FOREIGN KEY (id_repuesto) REFERENCES public.repuesto(id_repuesto);


--
-- TOC entry 4788 (class 2606 OID 238953)
-- Name: requerimiento fk_req_servicio; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.requerimiento
    ADD CONSTRAINT fk_req_servicio FOREIGN KEY (id_servicio) REFERENCES public.servicios(id_servicio);


--
-- TOC entry 4789 (class 2606 OID 238973)
-- Name: tel_clientes fk_tel_clientes; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tel_clientes
    ADD CONSTRAINT fk_tel_clientes FOREIGN KEY (dni) REFERENCES public.clientes(dni);


--
-- TOC entry 4776 (class 2606 OID 238867)
-- Name: vehiculos fk_vehiculos; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehiculos
    ADD CONSTRAINT fk_vehiculos FOREIGN KEY (dni) REFERENCES public.clientes(dni);


--
-- TOC entry 4778 (class 2606 OID 279808)
-- Name: servicios servicios_id_mecanico_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicios
    ADD CONSTRAINT servicios_id_mecanico_fkey FOREIGN KEY (id_mecanico) REFERENCES public.mecanico(id_mecanico);


--
-- TOC entry 4779 (class 2606 OID 279818)
-- Name: servicios servicios_id_repuesto_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicios
    ADD CONSTRAINT servicios_id_repuesto_fkey FOREIGN KEY (id_repuesto) REFERENCES public.repuesto(id_repuesto);


--
-- TOC entry 4780 (class 2606 OID 279813)
-- Name: servicios servicios_matricula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicios
    ADD CONSTRAINT servicios_matricula_fkey FOREIGN KEY (matricula) REFERENCES public.vehiculos(matricula);


--
-- TOC entry 4967 (class 0 OID 0)
-- Dependencies: 5
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT ALL ON SCHEMA public TO admin_taller WITH GRANT OPTION;


--
-- TOC entry 4968 (class 0 OID 0)
-- Dependencies: 225
-- Name: TABLE bitacora; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.bitacora TO rol_admin;
GRANT SELECT ON TABLE public.bitacora TO rol_consulta;
GRANT ALL ON TABLE public.bitacora TO admin_taller;
GRANT SELECT,INSERT ON TABLE public.bitacora TO recepcion;


--
-- TOC entry 4970 (class 0 OID 0)
-- Dependencies: 224
-- Name: SEQUENCE bitacora_id_bitacora_seq; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON SEQUENCE public.bitacora_id_bitacora_seq TO admin_taller;
GRANT SELECT,USAGE ON SEQUENCE public.bitacora_id_bitacora_seq TO recepcion;


--
-- TOC entry 4971 (class 0 OID 0)
-- Dependencies: 215
-- Name: TABLE clientes; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.clientes TO rol_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE public.clientes TO rol_recepcion;
GRANT SELECT ON TABLE public.clientes TO rol_consulta;
GRANT ALL ON TABLE public.clientes TO admin_taller;
GRANT SELECT,INSERT,UPDATE ON TABLE public.clientes TO recepcion;


--
-- TOC entry 4972 (class 0 OID 0)
-- Dependencies: 221
-- Name: TABLE detalle; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.detalle TO rol_admin;
GRANT SELECT ON TABLE public.detalle TO rol_consulta;
GRANT ALL ON TABLE public.detalle TO admin_taller;


--
-- TOC entry 4973 (class 0 OID 0)
-- Dependencies: 218
-- Name: TABLE factura; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.factura TO rol_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE public.factura TO rol_recepcion;
GRANT SELECT ON TABLE public.factura TO rol_consulta;
GRANT ALL ON TABLE public.factura TO admin_taller;
GRANT SELECT,INSERT,UPDATE ON TABLE public.factura TO recepcion;


--
-- TOC entry 4974 (class 0 OID 0)
-- Dependencies: 231
-- Name: TABLE facturas; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.facturas TO admin_taller WITH GRANT OPTION;
GRANT SELECT ON TABLE public.facturas TO rol_consulta;


--
-- TOC entry 4976 (class 0 OID 0)
-- Dependencies: 222
-- Name: TABLE mantenimiento; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.mantenimiento TO rol_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE public.mantenimiento TO rol_mecanico;
GRANT SELECT ON TABLE public.mantenimiento TO rol_consulta;
GRANT ALL ON TABLE public.mantenimiento TO admin_taller;


--
-- TOC entry 4977 (class 0 OID 0)
-- Dependencies: 217
-- Name: TABLE mecanico; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.mecanico TO rol_admin;
GRANT SELECT ON TABLE public.mecanico TO rol_consulta;
GRANT ALL ON TABLE public.mecanico TO admin_taller;


--
-- TOC entry 4978 (class 0 OID 0)
-- Dependencies: 220
-- Name: TABLE repuesto; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.repuesto TO rol_admin;
GRANT SELECT ON TABLE public.repuesto TO rol_consulta;
GRANT ALL ON TABLE public.repuesto TO admin_taller;


--
-- TOC entry 4979 (class 0 OID 0)
-- Dependencies: 223
-- Name: TABLE requerimiento; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.requerimiento TO rol_admin;
GRANT SELECT ON TABLE public.requerimiento TO rol_consulta;
GRANT ALL ON TABLE public.requerimiento TO admin_taller;


--
-- TOC entry 4980 (class 0 OID 0)
-- Dependencies: 219
-- Name: TABLE servicios; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.servicios TO rol_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE public.servicios TO rol_mecanico;
GRANT SELECT ON TABLE public.servicios TO rol_consulta;
GRANT ALL ON TABLE public.servicios TO admin_taller;


--
-- TOC entry 4981 (class 0 OID 0)
-- Dependencies: 226
-- Name: TABLE tel_clientes; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.tel_clientes TO rol_admin;
GRANT SELECT ON TABLE public.tel_clientes TO rol_consulta;
GRANT ALL ON TABLE public.tel_clientes TO admin_taller;


--
-- TOC entry 4982 (class 0 OID 0)
-- Dependencies: 216
-- Name: TABLE vehiculos; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.vehiculos TO rol_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE public.vehiculos TO rol_recepcion;
GRANT SELECT ON TABLE public.vehiculos TO rol_consulta;
GRANT ALL ON TABLE public.vehiculos TO admin_taller;
GRANT SELECT,INSERT,UPDATE ON TABLE public.vehiculos TO recepcion;


--
-- TOC entry 4983 (class 0 OID 0)
-- Dependencies: 227
-- Name: TABLE vw_clientes_vehiculos; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.vw_clientes_vehiculos TO admin_taller WITH GRANT OPTION;
GRANT SELECT ON TABLE public.vw_clientes_vehiculos TO rol_consulta;


--
-- TOC entry 4984 (class 0 OID 0)
-- Dependencies: 229
-- Name: TABLE vw_facturacion; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.vw_facturacion TO admin_taller WITH GRANT OPTION;
GRANT SELECT ON TABLE public.vw_facturacion TO rol_consulta;


--
-- TOC entry 4985 (class 0 OID 0)
-- Dependencies: 228
-- Name: TABLE vw_mantenimientos; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.vw_mantenimientos TO admin_taller WITH GRANT OPTION;
GRANT SELECT ON TABLE public.vw_mantenimientos TO rol_consulta;


--
-- TOC entry 2096 (class 826 OID 238978)
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT ALL ON TABLES TO admin_taller WITH GRANT OPTION;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public GRANT SELECT ON TABLES TO rol_consulta;


-- Completed on 2026-12-08 20:25:44

--
-- PostgreSQL database dump complete
--

\unrestrict btabdsK8ccUtJFnHM31j1JkOc40aCYfGNh17HxzYKCkpcuSL0osQbIT4vU3WjyE

