--
-- PostgreSQL database dump
--


-- Dumped from database version 16.15
-- Dumped by pg_dump version 16.15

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: asignaturas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.asignaturas (
    codigo character varying(8) NOT NULL,
    nombre character varying(50) NOT NULL,
    creditos_teoria numeric(3,1) NOT NULL,
    creditos_practica numeric(3,1) NOT NULL,
    nivel character varying(20) NOT NULL,
    id_departamento integer NOT NULL,
    cupo_maximo integer DEFAULT 30,
    activa boolean DEFAULT true,
    CONSTRAINT chk_asig_nivel CHECK (((nivel)::text = ANY ((ARRAY['Básico'::character varying, 'Intermedio'::character varying, 'Avanzado'::character varying, 'Especialización'::character varying])::text[])))
);


--
-- Name: autores_publicacion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.autores_publicacion (
    id_autoria integer NOT NULL,
    id_publicacion integer NOT NULL,
    dni_autor character varying(10),
    orden_autoria integer NOT NULL
);


--
-- Name: autores_publicacion_id_autoria_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.autores_publicacion_id_autoria_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: autores_publicacion_id_autoria_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.autores_publicacion_id_autoria_seq OWNED BY public.autores_publicacion.id_autoria;


--
-- Name: colaboradores_proyecto; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.colaboradores_proyecto (
    id_colaboracion integer NOT NULL,
    id_proyecto integer NOT NULL,
    dni_colaborador character varying(10),
    rol character varying(50),
    horas_semanales integer,
    fecha_inicio date NOT NULL,
    fecha_fin date
);


--
-- Name: colaboradores_proyecto_id_colaboracion_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.colaboradores_proyecto_id_colaboracion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: colaboradores_proyecto_id_colaboracion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.colaboradores_proyecto_id_colaboracion_seq OWNED BY public.colaboradores_proyecto.id_colaboracion;


--
-- Name: departamentos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.departamentos (
    id_departamento integer NOT NULL,
    nombre character varying(50) NOT NULL,
    presupuesto numeric(10,2),
    edificio character varying(20),
    telefono character varying(15)
);


--
-- Name: departamentos_id_departamento_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.departamentos_id_departamento_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: departamentos_id_departamento_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.departamentos_id_departamento_seq OWNED BY public.departamentos.id_departamento;


--
-- Name: estudiantes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.estudiantes (
    matricula character varying(12) NOT NULL,
    nombre character varying(40) NOT NULL,
    apellido character varying(40) NOT NULL,
    fecha_nacimiento date NOT NULL,
    email character varying(50) NOT NULL,
    telefono character varying(15),
    direccion character varying(100),
    fecha_ingreso date NOT NULL,
    creditos_acumulados integer DEFAULT 0,
    promedio numeric(4,2) DEFAULT 0.00,
    tutor_dni character varying(10),
    activo boolean DEFAULT true
);


--
-- Name: grupos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.grupos (
    id_grupo integer NOT NULL,
    codigo_asignatura character varying(8) NOT NULL,
    dni_profesor character varying(10),
    numero_grupo character varying(5) NOT NULL,
    horario character varying(30),
    aula character varying(10),
    cupo integer DEFAULT 30,
    inscritos integer DEFAULT 0,
    semestre character varying(10) NOT NULL
);


--
-- Name: inscripciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inscripciones (
    id_inscripcion integer NOT NULL,
    matricula_estudiante character varying(12) NOT NULL,
    id_grupo integer NOT NULL,
    fecha_inscripcion date NOT NULL,
    calificacion_parcial1 numeric(4,2),
    calificacion_parcial2 numeric(4,2),
    calificacion_parcial3 numeric(4,2),
    calificacion_final numeric(4,2),
    estado character varying(10) DEFAULT 'Inscrito'::character varying,
    CONSTRAINT chk_insc_estado CHECK (((estado)::text = ANY ((ARRAY['Inscrito'::character varying, 'Cursando'::character varying, 'Aprobado'::character varying, 'Reprobado'::character varying, 'Retirado'::character varying])::text[])))
);


--
-- Name: profesores; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profesores (
    dni character varying(10) NOT NULL,
    nombre character varying(40) NOT NULL,
    apellido character varying(40) NOT NULL,
    categoria character varying(3) NOT NULL,
    id_departamento integer,
    fecha_ingreso date NOT NULL,
    salario numeric(8,2) NOT NULL,
    email character varying(50),
    jefe_departamento boolean DEFAULT false,
    CONSTRAINT chk_prof_categoria CHECK (((categoria)::text = ANY ((ARRAY['TIT'::character varying, 'ASO'::character varying, 'AUX'::character varying, 'VIS'::character varying])::text[])))
);


--
-- Name: estadisticas_generales; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.estadisticas_generales AS
 SELECT 'Departamentos'::text AS entidad,
    count(*) AS total
   FROM public.departamentos
UNION ALL
 SELECT 'Profesores'::text AS entidad,
    count(*) AS total
   FROM public.profesores
UNION ALL
 SELECT 'Asignaturas'::text AS entidad,
    count(*) AS total
   FROM public.asignaturas
UNION ALL
 SELECT 'Estudiantes'::text AS entidad,
    count(*) AS total
   FROM public.estudiantes
UNION ALL
 SELECT 'Grupos'::text AS entidad,
    count(*) AS total
   FROM public.grupos
UNION ALL
 SELECT 'Inscripciones'::text AS entidad,
    count(*) AS total
   FROM public.inscripciones;


--
-- Name: evaluaciones_docentes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evaluaciones_docentes (
    id_evaluacion integer NOT NULL,
    id_grupo integer NOT NULL,
    matricula_estudiante character varying(12) NOT NULL,
    puntaje_dominio integer,
    puntaje_metodologia integer,
    puntaje_puntualidad integer,
    puntaje_comunicacion integer,
    comentarios text,
    fecha_evaluacion date NOT NULL,
    CONSTRAINT chk_eval_comunicacion CHECK (((puntaje_comunicacion >= 1) AND (puntaje_comunicacion <= 5))),
    CONSTRAINT chk_eval_dominio CHECK (((puntaje_dominio >= 1) AND (puntaje_dominio <= 5))),
    CONSTRAINT chk_eval_metodologia CHECK (((puntaje_metodologia >= 1) AND (puntaje_metodologia <= 5))),
    CONSTRAINT chk_eval_puntualidad CHECK (((puntaje_puntualidad >= 1) AND (puntaje_puntualidad <= 5)))
);


--
-- Name: evaluaciones_docentes_id_evaluacion_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.evaluaciones_docentes_id_evaluacion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: evaluaciones_docentes_id_evaluacion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.evaluaciones_docentes_id_evaluacion_seq OWNED BY public.evaluaciones_docentes.id_evaluacion;


--
-- Name: grupos_id_grupo_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.grupos_id_grupo_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: grupos_id_grupo_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.grupos_id_grupo_seq OWNED BY public.grupos.id_grupo;


--
-- Name: historial_cambios_academicos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.historial_cambios_academicos (
    id_cambio integer NOT NULL,
    tipo_cambio character varying(25) NOT NULL,
    entidad_afectada character varying(20),
    id_entidad_anterior character varying(12),
    id_entidad_nueva character varying(12),
    fecha_cambio timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    usuario_responsable character varying(50),
    motivo text,
    CONSTRAINT chk_hist_tipo CHECK (((tipo_cambio)::text = ANY ((ARRAY['Cambio_Grupo'::character varying, 'Cambio_Tutor'::character varying, 'Cambio_Departamento'::character varying, 'Cambio_Codigo'::character varying])::text[])))
);


--
-- Name: historial_cambios_academicos_id_cambio_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.historial_cambios_academicos_id_cambio_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: historial_cambios_academicos_id_cambio_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.historial_cambios_academicos_id_cambio_seq OWNED BY public.historial_cambios_academicos.id_cambio;


--
-- Name: inscripciones_id_inscripcion_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.inscripciones_id_inscripcion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: inscripciones_id_inscripcion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.inscripciones_id_inscripcion_seq OWNED BY public.inscripciones.id_inscripcion;


--
-- Name: politicas_integridad; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.politicas_integridad AS
 SELECT tc.table_name AS tabla,
    kcu.column_name AS campo_fk,
    ccu.table_name AS tabla_referenciada,
    rc.delete_rule AS on_delete,
    rc.update_rule AS on_update
   FROM (((information_schema.referential_constraints rc
     JOIN information_schema.table_constraints tc ON ((((tc.constraint_name)::name = (rc.constraint_name)::name) AND ((tc.constraint_schema)::name = (rc.constraint_schema)::name))))
     JOIN information_schema.key_column_usage kcu ON ((((kcu.constraint_name)::name = (rc.constraint_name)::name) AND ((kcu.constraint_schema)::name = (rc.constraint_schema)::name))))
     JOIN information_schema.constraint_column_usage ccu ON ((((ccu.constraint_name)::name = (rc.constraint_name)::name) AND ((ccu.constraint_schema)::name = (rc.constraint_schema)::name))))
  WHERE ((tc.table_schema)::name = 'public'::name);


--
-- Name: prerequisitos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prerequisitos (
    id_prerequisito integer NOT NULL,
    asignatura character varying(8) NOT NULL,
    prerequisito character varying(8) NOT NULL,
    obligatorio boolean DEFAULT true,
    CONSTRAINT chk_prereq_self CHECK (((asignatura)::text <> (prerequisito)::text))
);


--
-- Name: prerequisitos_id_prerequisito_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.prerequisitos_id_prerequisito_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: prerequisitos_id_prerequisito_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.prerequisitos_id_prerequisito_seq OWNED BY public.prerequisitos.id_prerequisito;


--
-- Name: proyectos_investigacion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.proyectos_investigacion (
    id_proyecto integer NOT NULL,
    titulo character varying(100) NOT NULL,
    descripcion text,
    dni_investigador_principal character varying(10) NOT NULL,
    id_departamento integer NOT NULL,
    fecha_inicio date NOT NULL,
    fecha_fin date,
    presupuesto numeric(10,2),
    estado character varying(15) DEFAULT 'Propuesto'::character varying,
    CONSTRAINT chk_proy_estado CHECK (((estado)::text = ANY ((ARRAY['Propuesto'::character varying, 'En_curso'::character varying, 'Finalizado'::character varying, 'Cancelado'::character varying])::text[])))
);


--
-- Name: proyectos_investigacion_id_proyecto_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.proyectos_investigacion_id_proyecto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: proyectos_investigacion_id_proyecto_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.proyectos_investigacion_id_proyecto_seq OWNED BY public.proyectos_investigacion.id_proyecto;


--
-- Name: publicaciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.publicaciones (
    id_publicacion integer NOT NULL,
    titulo character varying(150) NOT NULL,
    revista character varying(100),
    anio integer NOT NULL,
    doi character varying(50),
    id_proyecto integer,
    tipo character varying(15) NOT NULL,
    CONSTRAINT chk_pub_tipo CHECK (((tipo)::text = ANY ((ARRAY['Artículo'::character varying, 'Conferencia'::character varying, 'Libro'::character varying, 'Capítulo'::character varying])::text[])))
);


--
-- Name: publicaciones_id_publicacion_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.publicaciones_id_publicacion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: publicaciones_id_publicacion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.publicaciones_id_publicacion_seq OWNED BY public.publicaciones.id_publicacion;


--
-- Name: tutorias; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tutorias (
    id_tutoria integer NOT NULL,
    dni_profesor character varying(10),
    matricula_estudiante character varying(12) NOT NULL,
    asignatura character varying(8),
    fecha_tutoria timestamp without time zone NOT NULL,
    duracion_minutos integer DEFAULT 60,
    tema character varying(100),
    observaciones text
);


--
-- Name: tutorias_id_tutoria_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tutorias_id_tutoria_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tutorias_id_tutoria_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tutorias_id_tutoria_seq OWNED BY public.tutorias.id_tutoria;


--
-- Name: autores_publicacion id_autoria; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.autores_publicacion ALTER COLUMN id_autoria SET DEFAULT nextval('public.autores_publicacion_id_autoria_seq'::regclass);


--
-- Name: colaboradores_proyecto id_colaboracion; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.colaboradores_proyecto ALTER COLUMN id_colaboracion SET DEFAULT nextval('public.colaboradores_proyecto_id_colaboracion_seq'::regclass);


--
-- Name: departamentos id_departamento; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departamentos ALTER COLUMN id_departamento SET DEFAULT nextval('public.departamentos_id_departamento_seq'::regclass);


--
-- Name: evaluaciones_docentes id_evaluacion; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluaciones_docentes ALTER COLUMN id_evaluacion SET DEFAULT nextval('public.evaluaciones_docentes_id_evaluacion_seq'::regclass);


--
-- Name: grupos id_grupo; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grupos ALTER COLUMN id_grupo SET DEFAULT nextval('public.grupos_id_grupo_seq'::regclass);


--
-- Name: historial_cambios_academicos id_cambio; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historial_cambios_academicos ALTER COLUMN id_cambio SET DEFAULT nextval('public.historial_cambios_academicos_id_cambio_seq'::regclass);


--
-- Name: inscripciones id_inscripcion; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inscripciones ALTER COLUMN id_inscripcion SET DEFAULT nextval('public.inscripciones_id_inscripcion_seq'::regclass);


--
-- Name: prerequisitos id_prerequisito; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prerequisitos ALTER COLUMN id_prerequisito SET DEFAULT nextval('public.prerequisitos_id_prerequisito_seq'::regclass);


--
-- Name: proyectos_investigacion id_proyecto; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proyectos_investigacion ALTER COLUMN id_proyecto SET DEFAULT nextval('public.proyectos_investigacion_id_proyecto_seq'::regclass);


--
-- Name: publicaciones id_publicacion; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.publicaciones ALTER COLUMN id_publicacion SET DEFAULT nextval('public.publicaciones_id_publicacion_seq'::regclass);


--
-- Name: tutorias id_tutoria; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutorias ALTER COLUMN id_tutoria SET DEFAULT nextval('public.tutorias_id_tutoria_seq'::regclass);


--
-- Data for Name: asignaturas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.asignaturas (codigo, nombre, creditos_teoria, creditos_practica, nivel, id_departamento, cupo_maximo, activa) FROM stdin;
CS101	Introducción a la Programación	4.0	2.0	Básico	1	40	t
CS102	Estructuras de Datos	4.0	2.0	Básico	1	35	t
CS201	Algoritmos Avanzados	4.0	2.0	Intermedio	1	30	t
CS202	Bases de Datos	4.0	3.0	Intermedio	1	35	t
CS301	Inteligencia Artificial	4.0	2.0	Avanzado	5	25	t
CS302	Aprendizaje Automático	4.0	3.0	Avanzado	5	20	t
CS401	Deep Learning	3.0	3.0	Especialización	5	15	t
MA101	Cálculo I	5.0	1.0	Básico	2	45	t
MA102	Cálculo II	5.0	1.0	Básico	2	40	t
MA201	Álgebra Lineal	4.0	2.0	Intermedio	2	35	t
MA301	Matemáticas Discretas	4.0	2.0	Avanzado	2	30	t
SE201	Ingeniería de Software I	4.0	2.0	Intermedio	3	35	t
SE202	Ingeniería de Software II	4.0	3.0	Intermedio	3	30	t
SE301	Arquitectura de Software	4.0	2.0	Avanzado	3	25	t
SI201	Sistemas de Información	4.0	2.0	Intermedio	4	30	t
SI301	Business Intelligence	3.0	3.0	Avanzado	4	25	t
NET201	Redes de Computadoras	4.0	3.0	Intermedio	6	30	t
NET301	Redes Avanzadas	3.0	3.0	Avanzado	6	20	t
SEC201	Fundamentos de Seguridad	4.0	2.0	Intermedio	7	30	t
SEC301	Criptografía	4.0	3.0	Avanzado	7	20	t
SEC401	Ethical Hacking	3.0	4.0	Especialización	7	15	t
\.


--
-- Data for Name: autores_publicacion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.autores_publicacion (id_autoria, id_publicacion, dni_autor, orden_autoria) FROM stdin;
1	1	P001	1
2	1	P002	2
3	1	P008	3
4	2	P007	1
5	2	P009	2
6	2	P001	3
7	3	P005	1
8	3	P004	2
9	4	P012	1
10	4	P013	2
11	4	P003	3
12	5	P010	1
13	5	P011	2
14	6	P006	1
15	6	P015	2
16	7	P012	1
17	7	P013	2
18	7	P007	3
19	8	P003	1
20	8	P014	2
21	9	P007	1
22	9	P009	2
23	10	P005	1
24	10	P004	2
\.


--
-- Data for Name: colaboradores_proyecto; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.colaboradores_proyecto (id_colaboracion, id_proyecto, dni_colaborador, rol, horas_semanales, fecha_inicio, fecha_fin) FROM stdin;
1	1	P002	Co-investigador	10	2023-01-15	\N
2	1	P008	Asistente de Investigación	15	2023-02-01	\N
3	2	P009	Co-investigador	12	2023-06-01	\N
4	2	P001	Asesor	5	2023-06-15	\N
5	3	P004	Co-investigador	10	2022-09-01	2024-09-01
6	4	P013	Co-investigador	12	2024-01-10	\N
7	4	P003	Asesor Matemático	6	2024-02-01	\N
8	5	P011	Co-investigador	10	2023-03-15	\N
9	6	P015	Co-investigador	8	2023-08-01	\N
10	7	P013	Co-investigador	10	2022-05-01	2024-05-01
11	7	P007	Asesor en IA	5	2022-06-01	2024-05-01
12	8	P014	Asistente de Investigación	12	2023-02-20	\N
\.


--
-- Data for Name: departamentos; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.departamentos (id_departamento, nombre, presupuesto, edificio, telefono) FROM stdin;
1	Ciencias de la Computación	500000.00	Edificio A	555-1000
2	Matemáticas	450000.00	Edificio B	555-2000
3	Ingeniería de Software	550000.00	Edificio C	555-3000
4	Sistemas de Información	480000.00	Edificio A	555-4000
5	Inteligencia Artificial	600000.00	Edificio D	555-5000
6	Redes y Telecomunicaciones	520000.00	Edificio E	555-6000
7	Seguridad Informática	530000.00	Edificio F	555-7000
\.


--
-- Data for Name: estudiantes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.estudiantes (matricula, nombre, apellido, fecha_nacimiento, email, telefono, direccion, fecha_ingreso, creditos_acumulados, promedio, tutor_dni, activo) FROM stdin;
2023-001	Juan	Pérez López	2005-03-15	juan.perez@estudiante.edu	555-0101	Calle Luna 123	2023-08-01	24	8.50	P001	t
2023-002	María	González Ruiz	2004-07-22	maria.gonzalez@estudiante.edu	555-0102	Av. Sol 456	2023-08-01	30	9.20	P001	t
2023-003	Pedro	Martínez Silva	2005-11-08	pedro.martinez@estudiante.edu	555-0103	Calle Estrella 789	2023-08-01	18	7.80	P002	t
2023-004	Laura	Sánchez Torres	2004-05-30	laura.sanchez@estudiante.edu	555-0104	Av. Libertad 321	2023-08-01	27	8.90	P003	t
2023-005	Diego	Ramírez Cruz	2005-09-12	diego.ramirez@estudiante.edu	555-0105	Calle Paz 654	2023-08-01	21	8.10	P003	t
2022-001	Carmen	Flores Vega	2003-12-25	carmen.flores@estudiante.edu	555-0106	Av. Central 147	2022-08-01	54	9.50	P005	t
2022-002	Roberto	Castro Mora	2004-02-18	roberto.castro@estudiante.edu	555-0107	Calle Norte 258	2022-08-01	48	8.70	P005	t
2022-003	Ana	Jiménez Ortiz	2003-08-05	ana.jimenez@estudiante.edu	555-0108	Av. Sur 369	2022-08-01	51	9.10	P007	t
2022-004	Luis	Torres Ramos	2004-06-14	luis.torres@estudiante.edu	555-0109	Calle Este 741	2022-08-01	45	8.40	P007	t
2022-005	Isabel	Vargas Núñez	2003-10-28	isabel.vargas@estudiante.edu	555-0110	Av. Oeste 852	2022-08-01	57	9.30	P010	t
2021-001	Andrés	Morales Herrera	2002-04-10	andres.morales@estudiante.edu	555-0111	Calle Reforma 963	2021-08-01	84	8.80	P012	t
2021-002	Gabriela	Ríos Delgado	2003-01-20	gabriela.rios@estudiante.edu	555-0112	Av. Juárez 159	2021-08-01	90	9.40	P012	t
2021-003	Francisco	Navarro Campos	2002-09-05	francisco.navarro@estudiante.edu	555-0113	Calle Hidalgo 753	2021-08-01	78	8.60	P001	t
2024-001	Valentina	Rojas Méndez	2006-02-28	valentina.rojas@estudiante.edu	555-0114	Av. Insurgentes 357	2024-08-01	12	8.20	P002	t
2024-002	Sebastián	Guzmán Parra	2005-12-10	sebastian.guzman@estudiante.edu	555-0115	Calle Madero 951	2024-08-01	9	7.90	P006	t
\.


--
-- Data for Name: evaluaciones_docentes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.evaluaciones_docentes (id_evaluacion, id_grupo, matricula_estudiante, puntaje_dominio, puntaje_metodologia, puntaje_puntualidad, puntaje_comunicacion, comentarios, fecha_evaluacion) FROM stdin;
1	1	2024-001	5	5	5	5	Excelente profesor, explica muy bien los conceptos	2024-10-15
2	1	2024-002	5	4	5	5	Muy buena metodología de enseñanza	2024-10-15
3	3	2023-001	5	5	5	4	Domina completamente el tema	2024-10-16
4	3	2023-002	5	5	5	5	Mejor profesor que he tenido	2024-10-16
5	7	2022-001	5	5	5	5	Inspirador y muy conocedor del tema	2024-10-17
6	7	2022-003	5	4	5	5	Excelente manejo de IA	2024-10-17
7	10	2024-001	4	5	5	4	Buen profesor, a veces va muy rápido	2024-10-18
8	12	2023-005	4	4	4	4	Buen profesor en general	2024-10-18
9	15	2023-004	5	5	4	5	Excelente en ingeniería de software	2024-10-19
10	20	2022-004	5	4	5	5	Muy buen profesor de redes	2024-10-20
\.


--
-- Data for Name: grupos; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.grupos (id_grupo, codigo_asignatura, dni_profesor, numero_grupo, horario, aula, cupo, inscritos, semestre) FROM stdin;
1	CS101	P001	A	Lun-Mie 8-10	A101	40	35	2024-1
2	CS101	P002	B	Mar-Jue 10-12	A102	40	40	2024-1
3	CS102	P001	A	Lun-Mie 10-12	A103	35	30	2024-1
4	CS102	P001	B	Mar-Jue 14-16	A104	35	28	2024-1
5	CS201	P002	A	Lun-Mie 14-16	A105	30	25	2024-1
6	CS202	P001	A	Mar-Jue 8-10	B201	35	32	2024-1
7	CS301	P007	A	Mie-Vie 10-12	D301	25	20	2024-1
8	CS302	P007	A	Lun-Mie 16-18	D302	20	15	2024-1
9	CS401	P009	A	Mar-Jue 16-18	D303	15	12	2024-1
10	MA101	P003	A	Lun-Mie-Vie 8-9	B101	45	40	2024-1
11	MA101	P014	B	Mar-Jue-Vie 9-10	B102	45	46	2024-1
12	MA102	P003	A	Lun-Mie-Vie 10-11	B103	40	35	2024-1
13	MA201	P003	A	Mar-Jue 14-16	B201	35	30	2024-1
14	MA301	P014	A	Mie-Vie 14-16	B202	30	22	2024-1
15	SE201	P004	A	Lun-Mie 8-10	C101	35	30	2024-1
16	SE202	P005	A	Mar-Jue 10-12	C102	30	25	2024-1
17	SE301	P005	A	Mie-Vie 14-16	C103	25	18	2024-1
18	SI201	P006	A	Lun-Mie 10-12	A201	30	28	2024-1
19	SI301	P015	A	Mar-Jue 14-16	A202	25	20	2024-1
20	NET201	P010	A	Lun-Mie 14-16	E101	30	27	2024-1
21	NET301	P011	A	Mar-Jue 16-18	E102	20	15	2024-1
22	SEC201	P012	A	Mie-Vie 8-10	F101	30	25	2024-1
23	SEC301	P013	A	Lun-Mie 16-18	F102	20	16	2024-1
24	SEC401	P012	A	Mar-Jue 18-20	F103	15	10	2024-1
\.


--
-- Data for Name: historial_cambios_academicos; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.historial_cambios_academicos (id_cambio, tipo_cambio, entidad_afectada, id_entidad_anterior, id_entidad_nueva, fecha_cambio, usuario_responsable, motivo) FROM stdin;
1	Cambio_Grupo	inscripcion	1	2	2026-11-04 00:58:09.048108	admin_academico	Conflicto de horario
2	Cambio_Tutor	estudiante	P002	P001	2026-11-04 00:58:09.048108	coordinador	Cambio de especialidad del estudiante
3	Cambio_Departamento	profesor	3	2	2026-11-04 00:58:09.048108	director	Reestructuración departamental
4	Cambio_Codigo	asignatura	CS100	CS101	2026-11-04 00:58:09.048108	admin_academico	Estandarización de códigos
\.


--
-- Data for Name: inscripciones; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.inscripciones (id_inscripcion, matricula_estudiante, id_grupo, fecha_inscripcion, calificacion_parcial1, calificacion_parcial2, calificacion_parcial3, calificacion_final, estado) FROM stdin;
1	2024-001	1	2024-08-15	8.00	7.50	\N	\N	Cursando
2	2024-001	10	2024-08-15	7.80	8.20	\N	\N	Cursando
3	2024-002	1	2024-08-15	8.50	8.00	\N	\N	Cursando
4	2024-002	10	2024-08-15	8.00	7.50	\N	\N	Cursando
5	2023-001	3	2024-08-15	9.00	8.50	9.00	8.83	Aprobado
6	2023-001	6	2024-08-15	8.50	9.00	\N	\N	Cursando
7	2023-002	3	2024-08-15	9.50	9.00	9.50	9.33	Aprobado
8	2023-002	5	2024-08-15	9.00	9.50	\N	\N	Cursando
9	2023-003	4	2024-08-15	7.50	7.00	8.00	7.50	Aprobado
10	2023-003	12	2024-08-15	7.80	8.00	\N	\N	Cursando
11	2023-004	13	2024-08-15	9.00	8.80	9.20	9.00	Aprobado
12	2023-004	15	2024-08-15	8.50	8.00	\N	\N	Cursando
13	2023-005	12	2024-08-15	8.00	7.50	8.50	8.00	Aprobado
14	2023-005	18	2024-08-15	8.20	8.50	\N	\N	Cursando
15	2022-001	7	2024-08-15	9.50	9.00	9.80	9.43	Aprobado
16	2022-001	8	2024-08-15	9.00	9.50	\N	\N	Cursando
17	2022-001	17	2024-08-15	9.20	9.00	9.50	9.23	Aprobado
18	2022-002	6	2024-08-15	8.50	8.00	8.80	8.43	Aprobado
19	2022-002	16	2024-08-15	8.00	8.50	\N	\N	Cursando
20	2022-003	7	2024-08-15	9.80	9.50	9.90	9.73	Aprobado
21	2022-003	19	2024-08-15	9.00	9.20	\N	\N	Cursando
22	2022-004	5	2024-08-15	8.00	8.50	8.20	8.23	Aprobado
23	2022-004	20	2024-08-15	8.50	8.00	\N	\N	Cursando
24	2022-005	20	2024-08-15	9.50	9.00	9.30	9.27	Aprobado
25	2022-005	21	2024-08-15	9.00	8.80	\N	\N	Cursando
26	2021-001	9	2024-08-15	8.50	8.80	\N	\N	Cursando
27	2021-001	23	2024-08-15	9.00	8.50	9.20	8.90	Aprobado
28	2021-002	9	2024-08-15	9.50	9.80	\N	\N	Cursando
29	2021-002	24	2024-08-15	9.80	9.50	9.90	9.73	Aprobado
30	2021-003	8	2024-08-15	8.80	8.50	9.00	8.77	Aprobado
31	2021-003	22	2024-08-15	8.50	9.00	\N	\N	Cursando
\.


--
-- Data for Name: prerequisitos; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.prerequisitos (id_prerequisito, asignatura, prerequisito, obligatorio) FROM stdin;
1	CS102	CS101	t
2	CS201	CS102	t
3	CS202	CS102	t
4	CS301	CS201	t
5	CS301	MA201	t
6	CS302	CS301	t
7	CS302	MA301	t
8	CS401	CS302	t
9	MA102	MA101	t
10	MA201	MA102	t
11	MA301	MA201	f
12	SE202	SE201	t
13	SE301	SE202	t
14	SI301	SI201	t
15	SI301	CS202	t
16	NET301	NET201	t
17	SEC301	SEC201	t
18	SEC301	MA301	t
19	SEC401	SEC301	t
\.


--
-- Data for Name: profesores; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.profesores (dni, nombre, apellido, categoria, id_departamento, fecha_ingreso, salario, email, jefe_departamento) FROM stdin;
P001	Ana	García Martínez	TIT	1	2015-09-01	55000.00	ana.garcia@uni.edu	t
P002	Luis	Pérez Rodríguez	ASO	1	2018-03-15	42000.00	luis.perez@uni.edu	f
P003	María	López Fernández	TIT	2	2010-06-20	58000.00	maria.lopez@uni.edu	t
P004	Carlos	Ruiz Sánchez	ASO	3	2020-01-10	40000.00	carlos.ruiz@uni.edu	f
P005	Laura	Gómez Torres	TIT	3	2012-09-01	56000.00	laura.gomez@uni.edu	t
P006	Jorge	Martín Díaz	ASO	4	2019-02-15	41000.00	jorge.martin@uni.edu	t
P007	Patricia	Hernández Cruz	TIT	5	2016-08-25	60000.00	patricia.hernandez@uni.edu	t
P008	Roberto	Silva Moreno	AUX	1	2021-01-10	32000.00	roberto.silva@uni.edu	f
P009	Carmen	Vega Ramírez	ASO	5	2017-05-20	43000.00	carmen.vega@uni.edu	f
P010	Miguel	Torres Castillo	TIT	6	2013-03-15	57000.00	miguel.torres@uni.edu	t
P011	Elena	Jiménez Ortiz	ASO	6	2018-09-01	42000.00	elena.jimenez@uni.edu	f
P012	Fernando	Castro Mora	TIT	7	2014-02-10	59000.00	fernando.castro@uni.edu	t
P013	Isabel	Ramos Vargas	ASO	7	2019-06-15	41000.00	isabel.ramos@uni.edu	f
P014	Diego	Flores Núñez	AUX	2	2022-01-20	30000.00	diego.flores@uni.edu	f
P015	Sofía	Mendoza Cruz	VIS	4	2023-02-01	38000.00	sofia.mendoza@uni.edu	f
\.


--
-- Data for Name: proyectos_investigacion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.proyectos_investigacion (id_proyecto, titulo, descripcion, dni_investigador_principal, id_departamento, fecha_inicio, fecha_fin, presupuesto, estado) FROM stdin;
1	Optimización de Algoritmos de Búsqueda	Investigación sobre algoritmos de búsqueda eficientes en grandes volúmenes de datos	P001	1	2023-01-15	2025-01-15	150000.00	En_curso
2	Machine Learning para Diagnóstico Médico	Aplicación de técnicas de ML en diagnóstico temprano de enfermedades	P007	5	2023-06-01	\N	250000.00	En_curso
3	Sistemas Distribuidos de Alta Disponibilidad	Desarrollo de arquitecturas distribuidas tolerantes a fallos	P005	3	2022-09-01	2024-09-01	180000.00	Finalizado
4	Criptografía Post-Cuántica	Investigación en algoritmos criptográficos resistentes a computación cuántica	P012	7	2024-01-10	\N	200000.00	En_curso
5	Optimización de Redes 5G	Mejora del rendimiento en redes de quinta generación	P010	6	2023-03-15	\N	175000.00	En_curso
6	Business Intelligence para PYMEs	Desarrollo de herramientas BI accesibles para pequeñas empresas	P006	4	2023-08-01	2024-12-31	120000.00	En_curso
7	Detección de Intrusiones con IA	Sistema de detección de amenazas usando inteligencia artificial	P012	7	2022-05-01	2024-05-01	190000.00	Finalizado
8	Modelado Matemático de Sistemas Complejos	Aplicación de matemáticas avanzadas a sistemas dinámicos	P003	2	2023-02-20	\N	140000.00	En_curso
\.


--
-- Data for Name: publicaciones; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.publicaciones (id_publicacion, titulo, revista, anio, doi, id_proyecto, tipo) FROM stdin;
1	Efficient Search Algorithms for Big Data Applications	Journal of Computer Science	2024	10.1234/jcs.2024.001	1	Artículo
2	Deep Learning Approaches for Medical Diagnosis	Nature Machine Intelligence	2024	10.1038/nmi.2024.045	2	Artículo
3	Distributed Systems: Theory and Practice	ACM Computing Surveys	2024	10.1145/acm.2024.123	3	Artículo
4	Post-Quantum Cryptography: A Survey	IEEE Security & Privacy	2024	10.1109/isp.2024.089	4	Artículo
5	5G Network Optimization Techniques	IEEE Communications Magazine	2024	10.1109/com.2024.567	5	Artículo
6	Business Intelligence for Small Enterprises	Information Systems Research	2024	10.1287/isr.2024.234	6	Artículo
7	AI-based Intrusion Detection Systems	Computers & Security	2023	10.1016/cs.2023.678	7	Artículo
8	Mathematical Modeling of Complex Systems	Applied Mathematics and Computation	2024	10.1016/amc.2024.345	8	Artículo
9	Machine Learning in Healthcare: Challenges and Opportunities	Proceedings of ICML 2024	2024	10.5555/icml.2024.789	2	Conferencia
10	Security in Distributed Cloud Environments	Cloud Computing Handbook	2024	10.1007/book.2024.456	3	Capítulo
\.


--
-- Data for Name: tutorias; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tutorias (id_tutoria, dni_profesor, matricula_estudiante, asignatura, fecha_tutoria, duracion_minutos, tema, observaciones) FROM stdin;
1	P001	2023-001	CS102	2024-09-15 10:00:00	60	Listas enlazadas y recursión	Estudiante muestra buen progreso
2	P001	2023-002	CS102	2024-09-20 14:00:00	90	Árboles binarios	Excelente comprensión del tema
3	P002	2023-003	CS201	2024-09-18 11:00:00	60	Análisis de complejidad algoritmica	Requiere más práctica
4	P003	2023-004	MA201	2024-09-22 15:00:00	60	Espacios vectoriales	Buena participación
5	P003	2023-005	MA102	2024-09-25 09:00:00	60	Integrales definidas	Necesita reforzar conceptos básicos
6	P005	2022-002	SE202	2024-10-01 16:00:00	75	Patrones de diseño	Excelente aplicación práctica
7	P007	2022-001	CS301	2024-10-05 10:00:00	90	Algoritmos genéticos	Estudiante muy interesado en el tema
8	P007	2022-003	CS301	2024-10-08 14:00:00	60	Redes neuronales básicas	Buen entendimiento teórico
9	P010	2022-004	NET201	2024-09-28 11:00:00	60	Protocolo TCP/IP	Requiere más práctica de laboratorio
10	P012	2021-001	SEC201	2024-10-03 15:00:00	60	Tipos de ataques cibernéticos	Muy participativo
11	P012	2021-002	SEC401	2024-10-10 16:00:00	90	Técnicas de penetration testing	Excelente nivel técnico
12	P001	2024-001	CS101	2024-10-12 10:00:00	45	Introducción a funciones	Primer tutoría, buen inicio
13	P006	2023-005	SI201	2024-10-07 13:00:00	60	Modelado de procesos de negocio	Buena comprensión conceptual
\.


--
-- Name: autores_publicacion_id_autoria_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.autores_publicacion_id_autoria_seq', 24, true);


--
-- Name: colaboradores_proyecto_id_colaboracion_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.colaboradores_proyecto_id_colaboracion_seq', 12, true);


--
-- Name: departamentos_id_departamento_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.departamentos_id_departamento_seq', 7, true);


--
-- Name: evaluaciones_docentes_id_evaluacion_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.evaluaciones_docentes_id_evaluacion_seq', 10, true);


--
-- Name: grupos_id_grupo_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.grupos_id_grupo_seq', 24, true);


--
-- Name: historial_cambios_academicos_id_cambio_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.historial_cambios_academicos_id_cambio_seq', 4, true);


--
-- Name: inscripciones_id_inscripcion_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.inscripciones_id_inscripcion_seq', 31, true);


--
-- Name: prerequisitos_id_prerequisito_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.prerequisitos_id_prerequisito_seq', 19, true);


--
-- Name: proyectos_investigacion_id_proyecto_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.proyectos_investigacion_id_proyecto_seq', 8, true);


--
-- Name: publicaciones_id_publicacion_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.publicaciones_id_publicacion_seq', 10, true);


--
-- Name: tutorias_id_tutoria_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tutorias_id_tutoria_seq', 13, true);


--
-- Name: asignaturas asignaturas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaturas
    ADD CONSTRAINT asignaturas_pkey PRIMARY KEY (codigo);


--
-- Name: autores_publicacion autores_publicacion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.autores_publicacion
    ADD CONSTRAINT autores_publicacion_pkey PRIMARY KEY (id_autoria);


--
-- Name: colaboradores_proyecto colaboradores_proyecto_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.colaboradores_proyecto
    ADD CONSTRAINT colaboradores_proyecto_pkey PRIMARY KEY (id_colaboracion);


--
-- Name: departamentos departamentos_nombre_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departamentos
    ADD CONSTRAINT departamentos_nombre_key UNIQUE (nombre);


--
-- Name: departamentos departamentos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departamentos
    ADD CONSTRAINT departamentos_pkey PRIMARY KEY (id_departamento);


--
-- Name: estudiantes estudiantes_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estudiantes
    ADD CONSTRAINT estudiantes_email_key UNIQUE (email);


--
-- Name: estudiantes estudiantes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estudiantes
    ADD CONSTRAINT estudiantes_pkey PRIMARY KEY (matricula);


--
-- Name: evaluaciones_docentes evaluaciones_docentes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluaciones_docentes
    ADD CONSTRAINT evaluaciones_docentes_pkey PRIMARY KEY (id_evaluacion);


--
-- Name: grupos grupos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grupos
    ADD CONSTRAINT grupos_pkey PRIMARY KEY (id_grupo);


--
-- Name: historial_cambios_academicos historial_cambios_academicos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historial_cambios_academicos
    ADD CONSTRAINT historial_cambios_academicos_pkey PRIMARY KEY (id_cambio);


--
-- Name: inscripciones inscripciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inscripciones
    ADD CONSTRAINT inscripciones_pkey PRIMARY KEY (id_inscripcion);


--
-- Name: prerequisitos prerequisitos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prerequisitos
    ADD CONSTRAINT prerequisitos_pkey PRIMARY KEY (id_prerequisito);


--
-- Name: profesores profesores_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profesores
    ADD CONSTRAINT profesores_email_key UNIQUE (email);


--
-- Name: profesores profesores_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profesores
    ADD CONSTRAINT profesores_pkey PRIMARY KEY (dni);


--
-- Name: proyectos_investigacion proyectos_investigacion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proyectos_investigacion
    ADD CONSTRAINT proyectos_investigacion_pkey PRIMARY KEY (id_proyecto);


--
-- Name: publicaciones publicaciones_doi_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.publicaciones
    ADD CONSTRAINT publicaciones_doi_key UNIQUE (doi);


--
-- Name: publicaciones publicaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.publicaciones
    ADD CONSTRAINT publicaciones_pkey PRIMARY KEY (id_publicacion);


--
-- Name: tutorias tutorias_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutorias
    ADD CONSTRAINT tutorias_pkey PRIMARY KEY (id_tutoria);


--
-- Name: autores_publicacion uq_autoria; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.autores_publicacion
    ADD CONSTRAINT uq_autoria UNIQUE (id_publicacion, orden_autoria);


--
-- Name: evaluaciones_docentes uq_evaluacion; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluaciones_docentes
    ADD CONSTRAINT uq_evaluacion UNIQUE (id_grupo, matricula_estudiante);


--
-- Name: grupos uq_grupo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grupos
    ADD CONSTRAINT uq_grupo UNIQUE (codigo_asignatura, numero_grupo, semestre);


--
-- Name: inscripciones uq_inscripcion; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inscripciones
    ADD CONSTRAINT uq_inscripcion UNIQUE (matricula_estudiante, id_grupo);


--
-- Name: prerequisitos uq_prereq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prerequisitos
    ADD CONSTRAINT uq_prereq UNIQUE (asignatura, prerequisito);


--
-- Name: idx_asig_departamento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asig_departamento ON public.asignaturas USING btree (id_departamento);


--
-- Name: idx_asig_nivel; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asig_nivel ON public.asignaturas USING btree (nivel);


--
-- Name: idx_autor_autor; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_autor_autor ON public.autores_publicacion USING btree (dni_autor);


--
-- Name: idx_autor_publicacion; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_autor_publicacion ON public.autores_publicacion USING btree (id_publicacion);


--
-- Name: idx_colab_colaborador; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_colab_colaborador ON public.colaboradores_proyecto USING btree (dni_colaborador);


--
-- Name: idx_colab_proyecto; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_colab_proyecto ON public.colaboradores_proyecto USING btree (id_proyecto);


--
-- Name: idx_est_activo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_est_activo ON public.estudiantes USING btree (activo);


--
-- Name: idx_est_tutor; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_est_tutor ON public.estudiantes USING btree (tutor_dni);


--
-- Name: idx_eval_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_eval_fecha ON public.evaluaciones_docentes USING btree (fecha_evaluacion);


--
-- Name: idx_grupo_profesor; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_grupo_profesor ON public.grupos USING btree (dni_profesor);


--
-- Name: idx_grupo_semestre; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_grupo_semestre ON public.grupos USING btree (semestre);


--
-- Name: idx_hist_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hist_fecha ON public.historial_cambios_academicos USING btree (fecha_cambio);


--
-- Name: idx_hist_tipo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hist_tipo ON public.historial_cambios_academicos USING btree (tipo_cambio);


--
-- Name: idx_insc_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_insc_estado ON public.inscripciones USING btree (estado);


--
-- Name: idx_insc_estudiante; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_insc_estudiante ON public.inscripciones USING btree (matricula_estudiante);


--
-- Name: idx_prereq_asignatura; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prereq_asignatura ON public.prerequisitos USING btree (asignatura);


--
-- Name: idx_prereq_prerequisito; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prereq_prerequisito ON public.prerequisitos USING btree (prerequisito);


--
-- Name: idx_prof_categoria; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prof_categoria ON public.profesores USING btree (categoria);


--
-- Name: idx_prof_departamento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prof_departamento ON public.profesores USING btree (id_departamento);


--
-- Name: idx_proy_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_proy_estado ON public.proyectos_investigacion USING btree (estado);


--
-- Name: idx_proy_investigador; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_proy_investigador ON public.proyectos_investigacion USING btree (dni_investigador_principal);


--
-- Name: idx_pub_anio; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pub_anio ON public.publicaciones USING btree (anio);


--
-- Name: idx_pub_tipo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pub_tipo ON public.publicaciones USING btree (tipo);


--
-- Name: idx_tut_estudiante; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tut_estudiante ON public.tutorias USING btree (matricula_estudiante);


--
-- Name: idx_tut_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tut_fecha ON public.tutorias USING btree (fecha_tutoria);


--
-- Name: idx_tut_profesor; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tut_profesor ON public.tutorias USING btree (dni_profesor);


--
-- Name: asignaturas fk_asig_depto; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaturas
    ADD CONSTRAINT fk_asig_depto FOREIGN KEY (id_departamento) REFERENCES public.departamentos(id_departamento) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: autores_publicacion fk_autor_prof; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.autores_publicacion
    ADD CONSTRAINT fk_autor_prof FOREIGN KEY (dni_autor) REFERENCES public.profesores(dni) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: autores_publicacion fk_autor_pub; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.autores_publicacion
    ADD CONSTRAINT fk_autor_pub FOREIGN KEY (id_publicacion) REFERENCES public.publicaciones(id_publicacion) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: colaboradores_proyecto fk_colab_prof; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.colaboradores_proyecto
    ADD CONSTRAINT fk_colab_prof FOREIGN KEY (dni_colaborador) REFERENCES public.profesores(dni) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: colaboradores_proyecto fk_colab_proy; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.colaboradores_proyecto
    ADD CONSTRAINT fk_colab_proy FOREIGN KEY (id_proyecto) REFERENCES public.proyectos_investigacion(id_proyecto) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: estudiantes fk_est_tutor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estudiantes
    ADD CONSTRAINT fk_est_tutor FOREIGN KEY (tutor_dni) REFERENCES public.profesores(dni) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: evaluaciones_docentes fk_eval_est; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluaciones_docentes
    ADD CONSTRAINT fk_eval_est FOREIGN KEY (matricula_estudiante) REFERENCES public.estudiantes(matricula) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: evaluaciones_docentes fk_eval_grupo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evaluaciones_docentes
    ADD CONSTRAINT fk_eval_grupo FOREIGN KEY (id_grupo) REFERENCES public.grupos(id_grupo) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: grupos fk_grupo_asig; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grupos
    ADD CONSTRAINT fk_grupo_asig FOREIGN KEY (codigo_asignatura) REFERENCES public.asignaturas(codigo) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: grupos fk_grupo_prof; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grupos
    ADD CONSTRAINT fk_grupo_prof FOREIGN KEY (dni_profesor) REFERENCES public.profesores(dni) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: inscripciones fk_insc_est; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inscripciones
    ADD CONSTRAINT fk_insc_est FOREIGN KEY (matricula_estudiante) REFERENCES public.estudiantes(matricula) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: inscripciones fk_insc_grupo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inscripciones
    ADD CONSTRAINT fk_insc_grupo FOREIGN KEY (id_grupo) REFERENCES public.grupos(id_grupo) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: prerequisitos fk_prereq_asig; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prerequisitos
    ADD CONSTRAINT fk_prereq_asig FOREIGN KEY (asignatura) REFERENCES public.asignaturas(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: prerequisitos fk_prereq_prereq; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prerequisitos
    ADD CONSTRAINT fk_prereq_prereq FOREIGN KEY (prerequisito) REFERENCES public.asignaturas(codigo) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: profesores fk_prof_depto; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profesores
    ADD CONSTRAINT fk_prof_depto FOREIGN KEY (id_departamento) REFERENCES public.departamentos(id_departamento) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: proyectos_investigacion fk_proy_depto; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proyectos_investigacion
    ADD CONSTRAINT fk_proy_depto FOREIGN KEY (id_departamento) REFERENCES public.departamentos(id_departamento) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: proyectos_investigacion fk_proy_invest; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proyectos_investigacion
    ADD CONSTRAINT fk_proy_invest FOREIGN KEY (dni_investigador_principal) REFERENCES public.profesores(dni) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: publicaciones fk_pub_proy; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.publicaciones
    ADD CONSTRAINT fk_pub_proy FOREIGN KEY (id_proyecto) REFERENCES public.proyectos_investigacion(id_proyecto) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: tutorias fk_tut_asig; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutorias
    ADD CONSTRAINT fk_tut_asig FOREIGN KEY (asignatura) REFERENCES public.asignaturas(codigo) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: tutorias fk_tut_est; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutorias
    ADD CONSTRAINT fk_tut_est FOREIGN KEY (matricula_estudiante) REFERENCES public.estudiantes(matricula) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: tutorias fk_tut_prof; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tutorias
    ADD CONSTRAINT fk_tut_prof FOREIGN KEY (dni_profesor) REFERENCES public.profesores(dni) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--


