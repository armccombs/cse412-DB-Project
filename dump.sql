--
-- PostgreSQL database dump
--

\restrict S0XFLdc9nATEDIZAI7qFfOE2trQtd0qLu99ATP6lSIGaOTJZvPsvBa6XoblUU0x

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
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
-- Name: fab; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fab (
    fab_id integer NOT NULL,
    fab_name character varying(100) NOT NULL
);


ALTER TABLE public.fab OWNER TO postgres;

--
-- Name: fab_fab_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.fab_fab_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.fab_fab_id_seq OWNER TO postgres;

--
-- Name: fab_fab_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.fab_fab_id_seq OWNED BY public.fab.fab_id;


--
-- Name: machine; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.machine (
    machine_id character varying(10) NOT NULL,
    machine_name character varying(50),
    machine_type character varying(50),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.machine OWNER TO postgres;

--
-- Name: machine_observation; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.machine_observation (
    observation_id integer NOT NULL,
    run_id integer NOT NULL,
    machine_id character varying(10) NOT NULL,
    simulation_time double precision NOT NULL,
    d_in character varying(255),
    l_6_out character varying(255),
    i_2_out character varying(255),
    machine_ready character varying(50),
    phase character varying(100),
    sigma double precision,
    load_time double precision,
    unload_time double precision,
    transport_time double precision,
    processing_time_1 double precision,
    processing_time_5 double precision,
    step_5 double precision,
    step_1 double precision,
    tl double precision,
    tn double precision
);


ALTER TABLE public.machine_observation OWNER TO postgres;

--
-- Name: simulation_run; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.simulation_run (
    run_id integer NOT NULL,
    run_name character varying(50) NOT NULL,
    run_timestamp timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    scenario_params jsonb,
    model_version character varying(50),
    end_time double precision,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.simulation_run OWNER TO postgres;

--
-- Name: machine_idle_analysis; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.machine_idle_analysis AS
 SELECT sr.run_name,
    m.machine_id,
    count(
        CASE
            WHEN ((mo.machine_ready)::text = 'idle'::text) THEN 1
            ELSE NULL::integer
        END) AS idle_observations,
    count(
        CASE
            WHEN ((mo.machine_ready)::text <> 'idle'::text) THEN 1
            ELSE NULL::integer
        END) AS busy_observations,
    round((((count(
        CASE
            WHEN ((mo.machine_ready)::text = 'idle'::text) THEN 1
            ELSE NULL::integer
        END))::numeric / (count(mo.observation_id))::numeric) * (100)::numeric), 2) AS idle_percentage
   FROM ((public.simulation_run sr
     JOIN public.machine_observation mo ON ((sr.run_id = mo.run_id)))
     JOIN public.machine m ON (((mo.machine_id)::text = (m.machine_id)::text)))
  GROUP BY sr.run_name, m.machine_id;


ALTER VIEW public.machine_idle_analysis OWNER TO postgres;

--
-- Name: machine_observation_observation_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.machine_observation_observation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.machine_observation_observation_id_seq OWNER TO postgres;

--
-- Name: machine_observation_observation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.machine_observation_observation_id_seq OWNED BY public.machine_observation.observation_id;


--
-- Name: machine_statistics; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.machine_statistics AS
 SELECT sr.run_name,
    m.machine_id,
    count(mo.observation_id) AS observation_count,
    min(mo.simulation_time) AS simulation_start,
    max(mo.simulation_time) AS simulation_end,
    avg(mo.load_time) AS avg_load_time,
    avg(mo.unload_time) AS avg_unload_time,
    avg(mo.processing_time_1) AS avg_processing_time,
    avg(mo.sigma) AS avg_sigma
   FROM ((public.simulation_run sr
     JOIN public.machine_observation mo ON ((sr.run_id = mo.run_id)))
     JOIN public.machine m ON (((mo.machine_id)::text = (m.machine_id)::text)))
  GROUP BY sr.run_name, m.machine_id;


ALTER VIEW public.machine_statistics OWNER TO postgres;

--
-- Name: machine_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.machine_type (
    machine_type_id integer NOT NULL,
    type_name character varying(50) NOT NULL,
    type_capacity integer NOT NULL,
    process_time double precision NOT NULL
);


ALTER TABLE public.machine_type OWNER TO postgres;

--
-- Name: machine_type_machine_type_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.machine_type_machine_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.machine_type_machine_type_id_seq OWNER TO postgres;

--
-- Name: machine_type_machine_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.machine_type_machine_type_id_seq OWNED BY public.machine_type.machine_type_id;


--
-- Name: process_event; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.process_event (
    event_id integer NOT NULL,
    run_id integer NOT NULL,
    machine_id character varying(10) NOT NULL,
    lot_id integer NOT NULL,
    route_id integer NOT NULL,
    step_id integer NOT NULL,
    proc_entry_time double precision NOT NULL,
    proc_end_time double precision NOT NULL
);


ALTER TABLE public.process_event OWNER TO postgres;

--
-- Name: process_event_event_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.process_event_event_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.process_event_event_id_seq OWNER TO postgres;

--
-- Name: process_event_event_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.process_event_event_id_seq OWNED BY public.process_event.event_id;


--
-- Name: process_step; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.process_step (
    route_id integer NOT NULL,
    step_id integer NOT NULL,
    step_name character varying(50) NOT NULL,
    operation_type character varying(50) NOT NULL,
    machine_type_id integer NOT NULL
);


ALTER TABLE public.process_step OWNER TO postgres;

--
-- Name: product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product (
    product_id integer NOT NULL,
    product_name character varying(50) NOT NULL
);


ALTER TABLE public.product OWNER TO postgres;

--
-- Name: product_product_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.product_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.product_product_id_seq OWNER TO postgres;

--
-- Name: product_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.product_product_id_seq OWNED BY public.product.product_id;


--
-- Name: route; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.route (
    route_id integer NOT NULL,
    product_id integer NOT NULL,
    route_version character varying(20) NOT NULL
);


ALTER TABLE public.route OWNER TO postgres;

--
-- Name: route_route_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.route_route_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.route_route_id_seq OWNER TO postgres;

--
-- Name: route_route_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.route_route_id_seq OWNED BY public.route.route_id;


--
-- Name: simulation_run_run_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.simulation_run_run_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.simulation_run_run_id_seq OWNER TO postgres;

--
-- Name: simulation_run_run_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.simulation_run_run_id_seq OWNED BY public.simulation_run.run_id;


--
-- Name: state_interval; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.state_interval (
    state_id integer NOT NULL,
    machine_id character varying(10) NOT NULL,
    run_id integer NOT NULL,
    state_code character varying(20) NOT NULL,
    state_start_time double precision NOT NULL,
    state_end_time double precision NOT NULL
);


ALTER TABLE public.state_interval OWNER TO postgres;

--
-- Name: state_interval_state_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.state_interval_state_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.state_interval_state_id_seq OWNER TO postgres;

--
-- Name: state_interval_state_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.state_interval_state_id_seq OWNED BY public.state_interval.state_id;


--
-- Name: state_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.state_type (
    state_code character varying(20) NOT NULL,
    state_status character varying(20) NOT NULL
);


ALTER TABLE public.state_type OWNER TO postgres;

--
-- Name: transducer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.transducer (
    transducer_id integer NOT NULL,
    transducer_name character varying(50) NOT NULL,
    transducer_type character varying(50),
    description text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.transducer OWNER TO postgres;

--
-- Name: transducer_reading; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.transducer_reading (
    reading_id integer NOT NULL,
    run_id integer NOT NULL,
    transducer_id integer NOT NULL,
    simulation_time double precision NOT NULL,
    solved_d double precision,
    solved_c double precision,
    solved_coo double precision,
    ariv_c double precision,
    ariv_coo_2 double precision,
    ariv_d double precision,
    ariv_coo_4 double precision,
    thruput_coo_2 double precision,
    thruput_c double precision,
    thruput_d double precision,
    thruput_coo_4 double precision,
    turn_around_coo_2 double precision,
    turn_around_c double precision,
    turn_around_d double precision,
    turn_around_coo_4 double precision,
    phase character varying(100),
    sigma double precision,
    compute_ta_c double precision,
    compute_ta_d double precision,
    compute_ta_coo_4 double precision,
    compute_ta_coo_2 double precision,
    compute_thru_c double precision,
    compute_thru_d double precision,
    compute_thru_coo_2 double precision,
    compute_thru_coo_4 double precision,
    tl double precision,
    tn double precision
);


ALTER TABLE public.transducer_reading OWNER TO postgres;

--
-- Name: transducer_metrics; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.transducer_metrics AS
 SELECT sr.run_name,
    t.transducer_name,
    count(tr.reading_id) AS reading_count,
    avg(tr.thruput_c) AS avg_throughput_c,
    avg(tr.thruput_d) AS avg_throughput_d,
    avg(tr.turn_around_c) AS avg_turnaround_c,
    avg(tr.turn_around_d) AS avg_turnaround_d,
    max(tr.solved_c) AS max_solved_c,
    max(tr.solved_d) AS max_solved_d
   FROM ((public.simulation_run sr
     JOIN public.transducer_reading tr ON ((sr.run_id = tr.run_id)))
     JOIN public.transducer t ON ((tr.transducer_id = t.transducer_id)))
  GROUP BY sr.run_name, t.transducer_name;


ALTER VIEW public.transducer_metrics OWNER TO postgres;

--
-- Name: transducer_reading_reading_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.transducer_reading_reading_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.transducer_reading_reading_id_seq OWNER TO postgres;

--
-- Name: transducer_reading_reading_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.transducer_reading_reading_id_seq OWNED BY public.transducer_reading.reading_id;


--
-- Name: transducer_transducer_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.transducer_transducer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.transducer_transducer_id_seq OWNER TO postgres;

--
-- Name: transducer_transducer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.transducer_transducer_id_seq OWNED BY public.transducer.transducer_id;


--
-- Name: wafer_lot; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.wafer_lot (
    lot_id integer NOT NULL,
    run_id integer NOT NULL,
    lot_code character varying(20) NOT NULL,
    product_id integer NOT NULL,
    release_time double precision NOT NULL
);


ALTER TABLE public.wafer_lot OWNER TO postgres;

--
-- Name: wafer_lot_lot_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.wafer_lot_lot_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.wafer_lot_lot_id_seq OWNER TO postgres;

--
-- Name: wafer_lot_lot_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.wafer_lot_lot_id_seq OWNED BY public.wafer_lot.lot_id;


--
-- Name: fab fab_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fab ALTER COLUMN fab_id SET DEFAULT nextval('public.fab_fab_id_seq'::regclass);


--
-- Name: machine_observation observation_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.machine_observation ALTER COLUMN observation_id SET DEFAULT nextval('public.machine_observation_observation_id_seq'::regclass);


--
-- Name: machine_type machine_type_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.machine_type ALTER COLUMN machine_type_id SET DEFAULT nextval('public.machine_type_machine_type_id_seq'::regclass);


--
-- Name: process_event event_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.process_event ALTER COLUMN event_id SET DEFAULT nextval('public.process_event_event_id_seq'::regclass);


--
-- Name: product product_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product ALTER COLUMN product_id SET DEFAULT nextval('public.product_product_id_seq'::regclass);


--
-- Name: route route_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.route ALTER COLUMN route_id SET DEFAULT nextval('public.route_route_id_seq'::regclass);


--
-- Name: simulation_run run_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.simulation_run ALTER COLUMN run_id SET DEFAULT nextval('public.simulation_run_run_id_seq'::regclass);


--
-- Name: state_interval state_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.state_interval ALTER COLUMN state_id SET DEFAULT nextval('public.state_interval_state_id_seq'::regclass);


--
-- Name: transducer transducer_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transducer ALTER COLUMN transducer_id SET DEFAULT nextval('public.transducer_transducer_id_seq'::regclass);


--
-- Name: transducer_reading reading_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transducer_reading ALTER COLUMN reading_id SET DEFAULT nextval('public.transducer_reading_reading_id_seq'::regclass);


--
-- Name: wafer_lot lot_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wafer_lot ALTER COLUMN lot_id SET DEFAULT nextval('public.wafer_lot_lot_id_seq'::regclass);


--
-- Data for Name: fab; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fab (fab_id, fab_name) FROM stdin;
1	Cascade Mini-Fab
\.


--
-- Data for Name: machine; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.machine (machine_id, machine_name, machine_type, created_at) FROM stdin;
a1	Machine A1	Type A	2026-11-22 21:49:08.212298
a2	Machine A2	Type A	2026-11-22 21:49:08.212298
b1	Machine B1	Type B	2026-11-22 21:49:08.212298
b2	Machine B2	Type B	2026-11-22 21:49:08.212298
c1	Machine C1	Type C	2026-11-22 21:49:08.212298
c2	Machine C2	Type C	2026-11-22 21:49:08.212298
d1	Machine D1	Type D	2026-11-22 21:49:08.212298
d2	Machine D2	Type D	2026-11-22 21:49:08.212298
e1	Machine E1	Type E	2026-11-22 21:49:08.212298
e2	Machine E2	Type E	2026-11-22 21:49:08.212298
f1	Machine F1	Type F	2026-11-22 21:49:08.212298
g1	Machine G1	Type G	2026-11-22 21:49:08.212298
h8	test	\N	2026-11-22 22:33:30.006016
\.


--
-- Data for Name: machine_observation; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.machine_observation (observation_id, run_id, machine_id, simulation_time, d_in, l_6_out, i_2_out, machine_ready, phase, sigma, load_time, unload_time, transport_time, processing_time_1, processing_time_5, step_5, step_1, tl, tn) FROM stdin;
\.


--
-- Data for Name: machine_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.machine_type (machine_type_id, type_name, type_capacity, process_time) FROM stdin;
1	Diffusion	3	225
2	Implantation	3	30
3	Lithography	1	55
\.


--
-- Data for Name: process_event; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.process_event (event_id, run_id, machine_id, lot_id, route_id, step_id, proc_entry_time, proc_end_time) FROM stdin;
1	1	a1	3	2	1	24	325.507
2	1	a1	2	2	1	24	325.507
3	1	a1	1	2	1	24	325.507
4	1	a1	9	2	1	325.507	624.347
5	1	a1	8	2	1	325.507	624.347
6	1	a1	7	2	1	325.507	624.347
7	1	a1	3	2	5	624.347	967.492
8	1	a1	1	2	5	624.347	967.492
9	1	a1	2	2	5	624.347	967.492
10	1	a1	9	2	5	967.492	1298.944
11	1	a1	7	2	5	967.492	1298.944
12	1	a1	8	2	5	967.492	1298.944
13	1	a1	15	2	1	1298.944	1608.811
14	1	a1	14	2	1	1298.944	1608.811
15	1	a1	13	2	1	1298.944	1608.811
16	1	a1	15	2	5	1835.138	2181.342
17	1	a1	13	2	5	1835.138	2181.342
18	1	a1	14	2	5	1835.138	2181.342
19	1	b1	6	2	1	60	361.507
20	1	b1	5	2	1	60	361.507
21	1	b1	4	2	1	60	361.507
22	1	b1	12	2	1	361.507	660.347
23	1	b1	11	2	1	361.507	660.347
24	1	b1	10	2	1	361.507	660.347
25	1	b1	6	2	5	660.347	1003.492
26	1	b1	4	2	5	660.347	1003.492
27	1	b1	5	2	5	660.347	1003.492
28	1	b1	12	2	5	1003.492	1334.944
29	1	b1	10	2	5	1003.492	1334.944
30	1	b1	11	2	5	1003.492	1334.944
31	1	b1	18	2	1	1334.944	1644.811
32	1	b1	17	2	1	1334.944	1644.811
33	1	b1	16	2	1	1334.944	1644.811
34	1	b1	18	2	5	1920.909	2267.113
35	1	b1	16	2	5	1920.909	2267.113
36	1	b1	17	2	5	1920.909	2267.113
37	1	c1	3	2	2	325.507	390.212
38	1	c1	2	2	2	325.507	390.212
39	1	c1	1	2	2	325.507	390.212
40	1	c1	3	2	4	490.715	555.819
41	1	c1	1	2	4	490.715	555.819
42	1	c1	2	2	4	490.715	555.819
43	1	c1	6	2	4	583.732	650.63
44	1	c1	4	2	4	583.732	650.63
45	1	c1	5	2	4	583.732	650.63
46	1	c1	12	2	2	660.347	724.635
47	1	c1	11	2	2	660.347	724.635
48	1	c1	10	2	2	660.347	724.635
49	1	c1	9	2	4	777.559	841.615
50	1	c1	7	2	4	777.559	841.615
51	1	c1	8	2	4	777.559	841.615
52	1	c1	12	2	4	867.73	933.3
53	1	c1	10	2	4	867.73	933.3
54	1	c1	11	2	4	867.73	933.3
55	1	c1	15	2	2	1608.811	1673.184
56	1	c1	14	2	2	1608.811	1673.184
57	1	c1	13	2	2	1608.811	1673.184
58	1	c1	15	2	4	1770.686	1835.138
59	1	c1	13	2	4	1770.686	1835.138
60	1	c1	14	2	4	1770.686	1835.138
61	1	c1	18	2	4	1858.034	1920.909
62	1	c1	16	2	4	1858.034	1920.909
63	1	c1	17	2	4	1858.034	1920.909
64	1	d1	6	2	2	361.507	426.212
65	1	d1	5	2	2	361.507	426.212
66	1	d1	4	2	2	361.507	426.212
67	1	d1	9	2	2	624.347	689.45
68	1	d1	8	2	2	624.347	689.45
69	1	d1	7	2	2	624.347	689.45
70	1	d1	18	2	2	1644.811	1711.708
71	1	d1	17	2	2	1644.811	1711.708
72	1	d1	16	2	2	1644.811	1711.708
73	1	e1	1	2	3	390.212	490.715
74	1	e1	4	2	3	490.715	583.732
75	1	e1	7	2	3	689.45	777.559
76	1	e1	10	2	3	777.559	867.73
77	1	e1	2	2	6	967.492	1019.66
78	1	e1	5	2	6	1019.66	1061.573
79	1	e1	8	2	6	1298.944	1340.534
80	1	e1	11	2	6	1340.534	1381.424
81	1	e1	13	2	3	1673.184	1770.686
82	1	e1	16	2	3	1770.686	1858.034
83	1	e1	14	2	6	2181.342	2234.024
84	1	e1	17	2	6	2267.113	2309.393
85	1	f1	2	2	3	390.212	490.715
86	1	f1	5	2	3	490.715	583.732
87	1	f1	8	2	3	689.45	777.559
88	1	f1	11	2	3	777.559	867.73
89	1	f1	1	2	6	967.492	1019.66
90	1	f1	4	2	6	1019.66	1061.573
91	1	f1	7	2	6	1298.944	1340.534
92	1	f1	10	2	6	1340.534	1381.424
93	1	f1	14	2	3	1673.184	1770.686
94	1	f1	17	2	3	1770.686	1858.034
95	1	f1	13	2	6	2181.342	2234.024
96	1	f1	16	2	6	2267.113	2309.393
97	1	g1	3	2	3	390.212	490.715
98	1	g1	6	2	3	490.715	583.732
99	1	g1	9	2	3	689.45	777.559
100	1	g1	12	2	3	777.559	867.73
101	1	g1	3	2	6	967.492	1019.66
102	1	g1	6	2	6	1019.66	1061.573
103	1	g1	9	2	6	1298.944	1340.534
104	1	g1	12	2	6	1340.534	1381.424
105	1	g1	15	2	3	1673.184	1770.686
106	1	g1	18	2	3	1770.686	1858.034
107	1	g1	15	2	6	2181.342	2234.024
108	1	g1	18	2	6	2267.113	2309.393
109	1	a2	3	2	7	1019.66	1321.167
110	1	a2	2	2	7	1019.66	1321.167
111	1	a2	1	2	7	1019.66	1321.167
112	1	a2	9	2	7	1340.534	1639.374
113	1	a2	8	2	7	1340.534	1639.374
114	1	a2	7	2	7	1340.534	1639.374
115	1	a2	3	2	11	1771.375	2114.52
116	1	a2	2	2	11	1771.375	2114.52
117	1	a2	1	2	11	1771.375	2114.52
118	1	a2	15	2	7	2234.024	2531.68
119	1	a2	14	2	7	2234.024	2531.68
120	1	a2	13	2	7	2234.024	2531.68
121	1	a2	9	2	11	2531.68	2871.614
122	1	a2	8	2	11	2531.68	2871.614
123	1	a2	7	2	11	2531.68	2871.614
124	1	a2	12	2	11	2975.359	3321.563
125	1	a2	11	2	11	2975.359	3321.563
126	1	a2	10	2	11	2975.359	3321.563
127	1	a2	15	2	11	3430.712	3759.644
128	1	a2	14	2	11	3430.712	3759.644
129	1	a2	13	2	11	3430.712	3759.644
130	1	a2	18	2	11	3889.251	4237.008
131	1	a2	17	2	11	3889.251	4237.008
132	1	a2	16	2	11	3889.251	4237.008
133	1	b2	6	2	7	1061.573	1363.08
134	1	b2	5	2	7	1061.573	1363.08
135	1	b2	4	2	7	1061.573	1363.08
136	1	b2	12	2	7	1381.424	1680.264
137	1	b2	11	2	7	1381.424	1680.264
138	1	b2	10	2	7	1381.424	1680.264
139	1	b2	6	2	11	2060.961	2404.107
140	1	b2	5	2	11	2060.961	2404.107
141	1	b2	4	2	11	2060.961	2404.107
142	1	b2	18	2	7	2404.107	2701.763
143	1	b2	17	2	7	2404.107	2701.763
144	1	b2	16	2	7	2404.107	2701.763
145	1	c2	3	2	8	1321.167	1385.872
146	1	c2	2	2	8	1321.167	1385.872
147	1	c2	1	2	8	1321.167	1385.872
148	1	c2	9	2	8	1639.374	1704.478
149	1	c2	8	2	8	1639.374	1704.478
150	1	c2	7	2	8	1639.374	1704.478
151	1	c2	3	2	10	1704.478	1771.375
152	1	c2	2	2	10	1704.478	1771.375
153	1	c2	1	2	10	1704.478	1771.375
154	1	c2	6	2	10	1996.673	2060.961
155	1	c2	5	2	10	1996.673	2060.961
156	1	c2	4	2	10	1996.673	2060.961
157	1	c2	9	2	10	2454.401	2518.456
158	1	c2	8	2	10	2454.401	2518.456
159	1	c2	7	2	10	2454.401	2518.456
160	1	c2	15	2	8	2531.68	2597.25
161	1	c2	14	2	8	2531.68	2597.25
162	1	c2	13	2	8	2531.68	2597.25
163	1	c2	18	2	8	2701.763	2766.136
164	1	c2	17	2	8	2701.763	2766.136
165	1	c2	16	2	8	2701.763	2766.136
166	1	c2	12	2	10	2910.906	2975.359
167	1	c2	11	2	10	2910.906	2975.359
168	1	c2	10	2	10	2910.906	2975.359
169	1	c2	15	2	10	3367.838	3430.712
170	1	c2	14	2	10	3367.838	3430.712
171	1	c2	13	2	10	3367.838	3430.712
172	1	c2	18	2	10	3824.419	3889.251
173	1	c2	17	2	10	3824.419	3889.251
174	1	c2	16	2	10	3824.419	3889.251
175	1	d2	6	2	8	1363.08	1427.784
176	1	d2	5	2	8	1363.08	1427.784
177	1	d2	4	2	8	1363.08	1427.784
178	1	d2	12	2	8	1680.264	1745.368
179	1	d2	11	2	8	1680.264	1745.368
180	1	d2	10	2	8	1680.264	1745.368
181	1	e2	1	2	9	1385.872	1486.376
182	1	e2	2	2	9	1486.376	1591.351
183	1	e2	3	2	9	1591.351	1692.81
184	1	e2	4	2	9	1692.81	1793.373
185	1	e2	5	2	9	1793.373	1894.634
186	1	e2	6	2	9	1894.634	1996.673
187	1	e2	7	2	9	1996.673	2095.78
188	1	e2	8	2	9	2095.78	2196.337
189	1	e2	1	2	12	2196.337	2248.632
190	1	e2	2	2	12	2248.632	2301.551
191	1	e2	3	2	12	2301.551	2355.018
192	1	e2	9	2	9	2355.018	2454.401
193	1	e2	4	2	12	2454.401	2506.475
194	1	e2	5	2	12	2506.475	2558.621
195	1	e2	6	2	12	2558.621	2611.617
196	1	e2	10	2	9	2611.617	2709.988
197	1	e2	11	2	9	2709.988	2811.799
198	1	e2	12	2	9	2811.799	2910.906
199	1	e2	7	2	12	2910.906	2962.353
200	1	e2	8	2	12	2962.353	3014.787
201	1	e2	9	2	12	3014.787	3067.235
202	1	e2	13	2	9	3067.235	3165.412
203	1	e2	14	2	9	3165.412	3266.832
204	1	e2	15	2	9	3266.832	3367.838
205	1	e2	10	2	12	3367.838	3420.054
206	1	e2	11	2	12	3420.054	3471.763
207	1	e2	12	2	12	3471.763	3524.99
208	1	e2	16	2	9	3524.99	3624.072
209	1	e2	17	2	9	3624.072	3723.729
210	1	e2	18	2	9	3723.729	3824.419
211	1	e2	13	2	12	3824.419	3876.973
212	1	e2	14	2	12	3876.973	3929.368
213	1	e2	15	2	12	3929.368	3981.571
214	1	e2	16	2	12	4237.008	4290.357
215	1	e2	17	2	12	4290.357	4342.14
216	1	e2	18	2	12	4342.14	4394.907
217	2	a1	21	2	1	24	325.507
218	2	a1	20	2	1	24	325.507
219	2	a1	19	2	1	24	325.507
220	2	a1	21	2	5	555.819	879.713
221	2	a1	19	2	5	555.819	879.713
222	2	a1	20	2	5	555.819	879.713
223	2	b1	24	2	1	60	361.507
224	2	b1	23	2	1	60	361.507
225	2	b1	22	2	1	60	361.507
226	2	b1	24	2	5	650.63	974.524
227	2	b1	22	2	5	650.63	974.524
228	2	b1	23	2	5	650.63	974.524
229	2	c1	21	2	2	325.507	390.212
230	2	c1	20	2	2	325.507	390.212
231	2	c1	19	2	2	325.507	390.212
232	2	c1	21	2	4	490.715	555.819
233	2	c1	19	2	4	490.715	555.819
234	2	c1	20	2	4	490.715	555.819
235	2	c1	24	2	4	583.732	650.63
236	2	c1	22	2	4	583.732	650.63
237	2	c1	23	2	4	583.732	650.63
238	2	d1	24	2	2	361.507	426.212
239	2	d1	23	2	2	361.507	426.212
240	2	d1	22	2	2	361.507	426.212
241	2	e1	19	2	3	390.212	490.715
242	2	e1	22	2	3	490.715	583.732
243	2	e1	20	2	6	879.713	931.748
244	2	e1	23	2	6	974.524	1015.859
245	2	f1	20	2	3	390.212	490.715
246	2	f1	23	2	3	490.715	583.732
247	2	f1	19	2	6	879.713	931.748
248	2	f1	22	2	6	974.524	1015.859
249	2	g1	21	2	3	390.212	490.715
250	2	g1	24	2	3	490.715	583.732
251	2	g1	21	2	6	879.713	931.748
252	2	g1	24	2	6	974.524	1015.859
253	2	a2	21	2	7	931.748	1233.254
254	2	a2	20	2	7	931.748	1233.254
255	2	a2	19	2	7	931.748	1233.254
256	2	a2	21	2	11	1671.794	1995.689
257	2	a2	20	2	11	1671.794	1995.689
258	2	a2	19	2	11	1671.794	1995.689
259	2	b2	24	2	7	1015.859	1317.366
260	2	b2	23	2	7	1015.859	1317.366
261	2	b2	22	2	7	1015.859	1317.366
262	2	b2	24	2	11	1973.048	2296.943
263	2	b2	23	2	11	1973.048	2296.943
264	2	b2	22	2	11	1973.048	2296.943
265	2	c2	21	2	8	1233.254	1297.959
266	2	c2	20	2	8	1233.254	1297.959
267	2	c2	19	2	8	1233.254	1297.959
268	2	c2	24	2	8	1317.366	1382.469
269	2	c2	23	2	8	1317.366	1382.469
270	2	c2	22	2	8	1317.366	1382.469
271	2	c2	21	2	10	1604.897	1671.794
272	2	c2	20	2	10	1604.897	1671.794
273	2	c2	19	2	10	1604.897	1671.794
274	2	c2	24	2	10	1908.76	1973.048
275	2	c2	23	2	10	1908.76	1973.048
276	2	c2	22	2	10	1908.76	1973.048
277	2	e2	19	2	9	1297.959	1398.463
278	2	e2	20	2	9	1398.463	1503.439
279	2	e2	21	2	9	1503.439	1604.897
280	2	e2	22	2	9	1604.897	1705.461
281	2	e2	23	2	9	1705.461	1806.721
282	2	e2	24	2	9	1806.721	1908.76
283	2	e2	19	2	12	1995.689	2047.553
284	2	e2	20	2	12	2047.553	2098.841
285	2	e2	21	2	12	2098.841	2150.257
286	2	e2	22	2	12	2296.943	2348.983
287	2	e2	23	2	12	2348.983	2401.57
288	2	e2	24	2	12	2401.57	2453.317
289	3	a1	27	2	1	12	313.507
290	3	a1	25	3	1	12	313.507
291	3	a1	26	2	1	12	313.507
292	3	a1	33	2	1	313.507	612.347
293	3	a1	31	3	1	313.507	612.347
294	3	a1	32	2	1	313.507	612.347
295	3	a1	26	2	5	612.347	955.492
296	3	a1	25	3	5	612.347	955.492
297	3	a1	27	2	5	612.347	955.492
298	3	a1	32	2	5	955.492	1286.944
299	3	a1	31	3	5	955.492	1286.944
300	3	a1	33	2	5	955.492	1286.944
301	3	b1	30	2	1	36	337.507
302	3	b1	28	3	1	36	337.507
303	3	b1	29	2	1	36	337.507
304	3	b1	36	2	1	337.507	636.347
305	3	b1	35	2	1	337.507	636.347
306	3	b1	34	2	1	337.507	636.347
307	3	b1	29	2	5	638.63	981.775
308	3	b1	28	3	5	638.63	981.775
309	3	b1	30	2	5	638.63	981.775
310	3	b1	35	2	5	981.775	1313.227
311	3	b1	34	2	5	981.775	1313.227
312	3	b1	36	2	5	981.775	1313.227
313	3	c1	27	2	2	313.507	378.212
314	3	c1	25	3	2	313.507	378.212
315	3	c1	26	2	2	313.507	378.212
316	3	c1	26	2	4	478.715	543.819
317	3	c1	25	3	4	478.715	543.819
318	3	c1	27	2	4	478.715	543.819
319	3	c1	29	2	4	571.732	638.63
320	3	c1	28	3	4	571.732	638.63
321	3	c1	30	2	4	571.732	638.63
322	3	c1	36	2	2	638.63	702.918
323	3	c1	35	2	2	638.63	702.918
324	3	c1	34	2	2	638.63	702.918
325	3	c1	32	2	4	765.559	829.615
326	3	c1	31	3	4	765.559	829.615
327	3	c1	33	2	4	765.559	829.615
328	3	c1	35	2	4	857.985	923.555
329	3	c1	34	2	4	857.985	923.555
330	3	c1	36	2	4	857.985	923.555
331	3	d1	30	2	2	337.507	402.212
332	3	d1	28	3	2	337.507	402.212
333	3	d1	29	2	2	337.507	402.212
334	3	d1	33	2	2	612.347	677.45
335	3	d1	31	3	2	612.347	677.45
336	3	d1	32	2	2	612.347	677.45
337	3	e1	26	2	3	378.212	478.715
338	3	e1	29	2	3	478.715	571.732
339	3	e1	32	2	3	677.45	765.559
340	3	e1	34	2	3	765.559	855.73
341	3	e1	27	2	6	955.492	1007.66
342	3	e1	30	2	6	1007.66	1049.573
343	3	e1	33	2	6	1286.944	1328.534
344	3	e1	36	2	6	1328.534	1369.424
345	3	f1	25	3	3	378.212	478.715
346	3	f1	28	3	3	478.715	571.732
347	3	f1	31	3	3	677.45	765.559
348	3	f1	35	2	3	765.559	857.985
349	3	f1	25	3	6	955.492	1009.873
350	3	f1	29	2	6	1009.873	1056.735
351	3	f1	31	3	6	1286.944	1333.962
352	3	f1	35	2	6	1333.962	1380.664
353	3	g1	27	2	3	378.212	478.715
354	3	g1	30	2	3	478.715	571.732
355	3	g1	33	2	3	677.45	765.559
356	3	g1	36	2	3	765.559	855.73
357	3	g1	26	2	6	955.492	1007.66
358	3	g1	28	3	6	1007.66	1054.54
359	3	g1	32	2	6	1286.944	1332.927
360	3	g1	34	2	6	1332.927	1374.758
361	3	a2	25	3	7	1009.873	1311.38
362	3	a2	27	2	7	1009.873	1311.38
363	3	a2	26	2	7	1009.873	1311.38
364	3	a2	31	3	7	1333.962	1632.802
365	3	a2	32	2	7	1333.962	1632.802
366	3	a2	33	2	7	1333.962	1632.802
367	3	a2	25	3	11	1739.389	2082.534
368	3	a2	27	2	11	1739.389	2082.534
369	3	a2	26	2	11	1739.389	2082.534
370	3	a2	31	3	11	2457.954	2789.405
371	3	a2	32	2	11	2457.954	2789.405
372	3	a2	33	2	11	2457.954	2789.405
373	3	a2	35	2	11	2906.205	3246.139
374	3	a2	34	2	11	2906.205	3246.139
375	3	a2	36	2	11	2906.205	3246.139
376	3	b2	29	2	7	1056.735	1358.242
377	3	b2	28	3	7	1056.735	1358.242
378	3	b2	30	2	7	1056.735	1358.242
379	3	b2	35	2	7	1380.664	1679.504
380	3	b2	34	2	7	1380.664	1679.504
381	3	b2	36	2	7	1380.664	1679.504
382	3	b2	29	2	11	2018.715	2361.86
383	3	b2	28	3	11	2018.715	2361.86
384	3	b2	30	2	11	2018.715	2361.86
385	3	c2	25	3	8	1311.38	1376.084
386	3	c2	27	2	8	1311.38	1376.084
387	3	c2	26	2	8	1311.38	1376.084
388	3	c2	31	3	8	1632.802	1697.906
389	3	c2	32	2	8	1632.802	1697.906
390	3	c2	33	2	8	1632.802	1697.906
391	3	c2	35	2	8	1697.906	1764.803
392	3	c2	34	2	8	1697.906	1764.803
393	3	c2	36	2	8	1697.906	1764.803
394	3	c2	29	2	10	1954.426	2018.715
395	3	c2	28	3	10	1954.426	2018.715
396	3	c2	30	2	10	1954.426	2018.715
397	3	c2	31	3	10	2393.898	2457.954
398	3	c2	32	2	10	2393.898	2457.954
399	3	c2	33	2	10	2393.898	2457.954
400	3	c2	35	2	10	2840.634	2906.205
401	3	c2	34	2	10	2840.634	2906.205
402	3	c2	36	2	10	2840.634	2906.205
403	3	d2	29	2	8	1358.242	1422.947
404	3	d2	28	3	8	1358.242	1422.947
405	3	d2	30	2	8	1358.242	1422.947
406	3	d2	25	3	10	1674.285	1739.389
407	3	d2	27	2	10	1674.285	1739.389
408	3	d2	26	2	10	1674.285	1739.389
409	3	e2	26	2	9	1376.084	1476.588
410	3	e2	27	2	9	1476.588	1581.564
411	3	e2	25	3	9	1581.564	1674.285
412	3	e2	30	2	9	1674.285	1769.247
413	3	e2	28	3	9	1769.247	1863.532
414	3	e2	29	2	9	1863.532	1954.426
415	3	e2	33	2	9	1954.426	2047.674
416	3	e2	32	2	9	2047.674	2143.744
417	3	e2	26	2	12	2143.744	2196.082
418	3	e2	27	2	12	2196.082	2248.482
419	3	e2	25	3	12	2248.482	2295.672
420	3	e2	31	3	9	2295.672	2393.898
421	3	e2	30	2	12	2393.898	2448.782
422	3	e2	28	3	12	2448.782	2496.714
423	3	e2	29	2	12	2496.714	2544.548
424	3	e2	36	2	9	2544.548	2645.544
425	3	e2	34	2	9	2645.544	2743.207
426	3	e2	35	2	9	2743.207	2840.634
427	3	e2	33	2	12	2840.634	2893.605
428	3	e2	32	2	12	2893.605	2946.255
429	3	e2	31	3	12	2946.255	2993.561
430	3	e2	36	2	12	3246.139	3293.568
431	3	e2	34	2	12	3293.568	3340.891
432	3	e2	35	2	12	3340.891	3387.503
433	4	a1	37	1	1	0	301.507
434	4	a1	38	3	1	0	301.507
435	4	a1	39	2	1	0	301.507
436	4	a1	43	1	1	301.507	600.347
437	4	a1	44	3	1	301.507	600.347
438	4	a1	45	2	1	301.507	600.347
439	4	a1	49	1	1	600.347	900.818
440	4	a1	50	3	1	600.347	900.818
441	4	a1	51	2	1	600.347	900.818
442	4	a1	41	2	5	900.818	1232.27
443	4	a1	38	3	5	900.818	1232.27
444	4	a1	39	2	5	900.818	1232.27
445	4	a1	46	1	5	1232.27	1572.205
446	4	a1	44	3	5	1232.27	1572.205
447	4	a1	43	1	5	1232.27	1572.205
448	4	a1	50	3	5	1572.205	1918.409
449	4	a1	49	1	5	1572.205	1918.409
450	4	a1	48	1	5	1572.205	1918.409
451	4	a1	63	2	1	1918.409	2227.435
452	4	a1	61	3	1	1918.409	2227.435
453	4	a1	62	2	1	1918.409	2227.435
454	4	a1	57	2	5	2227.435	2575.193
455	4	a1	56	3	5	2227.435	2575.193
456	4	a1	53	2	5	2227.435	2575.193
457	4	a1	63	2	5	2575.193	2913.064
458	4	a1	62	2	5	2575.193	2913.064
459	4	a1	59	2	5	2575.193	2913.064
460	4	a1	69	2	1	2913.064	3210.006
461	4	a1	68	2	1	2913.064	3210.006
462	4	a1	67	2	1	2913.064	3210.006
463	4	a1	64	3	5	3415.44	3747.187
464	4	a1	66	2	5	3415.44	3747.187
465	4	a1	65	2	5	3415.44	3747.187
466	4	a1	71	2	5	3747.187	4086.65
467	4	a1	72	2	5	3747.187	4086.65
468	4	a1	70	2	5	3747.187	4086.65
469	4	b1	42	1	1	16	317.507
470	4	b1	41	2	1	16	317.507
471	4	b1	40	1	1	16	317.507
472	4	b1	48	1	1	317.507	616.347
473	4	b1	47	2	1	317.507	616.347
474	4	b1	46	1	1	317.507	616.347
475	4	b1	54	1	1	616.347	916.818
476	4	b1	53	2	1	616.347	916.818
477	4	b1	52	1	1	616.347	916.818
478	4	b1	40	1	5	916.818	1248.27
479	4	b1	42	1	5	916.818	1248.27
480	4	b1	37	1	5	916.818	1248.27
481	4	b1	51	2	5	1248.27	1588.205
482	4	b1	47	2	5	1248.27	1588.205
483	4	b1	45	2	5	1248.27	1588.205
484	4	b1	55	1	1	1588.205	1890.701
485	4	b1	56	3	1	1588.205	1890.701
486	4	b1	57	2	1	1588.205	1890.701
487	4	b1	60	1	1	1890.701	2199.728
488	4	b1	59	2	1	1890.701	2199.728
489	4	b1	58	1	1	1890.701	2199.728
490	4	b1	55	1	5	2199.728	2547.485
491	4	b1	54	1	5	2199.728	2547.485
492	4	b1	52	1	5	2199.728	2547.485
493	4	b1	61	3	5	2547.485	2885.356
494	4	b1	60	1	5	2547.485	2885.356
495	4	b1	58	1	5	2547.485	2885.356
496	4	b1	66	2	1	2885.356	3182.299
497	4	b1	64	3	1	2885.356	3182.299
498	4	b1	65	2	1	2885.356	3182.299
499	4	b1	72	2	1	3182.299	3473.428
500	4	b1	71	2	1	3182.299	3473.428
501	4	b1	70	2	1	3182.299	3473.428
502	4	b1	69	2	5	3509.139	3848.602
503	4	b1	67	2	5	3509.139	3848.602
504	4	b1	68	2	5	3509.139	3848.602
505	4	c1	37	1	2	301.507	366.212
506	4	c1	38	3	2	301.507	366.212
507	4	c1	39	2	2	301.507	366.212
508	4	c1	38	3	4	466.715	531.819
509	4	c1	37	1	4	466.715	531.819
510	4	c1	39	2	4	466.715	531.819
511	4	c1	41	2	4	564.031	630.928
512	4	c1	40	1	4	564.031	630.928
513	4	c1	42	1	4	564.031	630.928
514	4	c1	48	1	2	630.928	695.217
515	4	c1	47	2	2	630.928	695.217
516	4	c1	46	1	2	630.928	695.217
517	4	c1	44	3	4	760.874	824.929
518	4	c1	45	2	4	760.874	824.929
519	4	c1	43	1	4	760.874	824.929
520	4	c1	48	1	4	856.596	922.166
521	4	c1	47	2	4	856.596	922.166
522	4	c1	46	1	4	856.596	922.166
523	4	c1	54	1	2	922.166	986.54
524	4	c1	53	2	2	922.166	986.54
525	4	c1	52	1	2	922.166	986.54
526	4	c1	50	3	4	1062.046	1126.498
527	4	c1	51	2	4	1062.046	1126.498
528	4	c1	49	1	4	1062.046	1126.498
529	4	c1	54	1	4	1153.753	1216.627
530	4	c1	53	2	4	1153.753	1216.627
531	4	c1	52	1	4	1153.753	1216.627
532	4	c1	55	1	2	1890.701	1955.533
533	4	c1	56	3	2	1890.701	1955.533
534	4	c1	57	2	2	1890.701	1955.533
535	4	c1	57	2	4	2069.958	2134.648
536	4	c1	56	3	4	2069.958	2134.648
537	4	c1	55	1	4	2069.958	2134.648
538	4	c1	60	1	2	2199.728	2264.892
539	4	c1	59	2	2	2199.728	2264.892
540	4	c1	58	1	2	2199.728	2264.892
541	4	c1	59	2	4	2362.553	2427.304
542	4	c1	60	1	4	2362.553	2427.304
543	4	c1	58	1	4	2362.553	2427.304
544	4	c1	61	3	4	2457.549	2522.335
545	4	c1	63	2	4	2457.549	2522.335
546	4	c1	62	2	4	2457.549	2522.335
547	4	c1	66	2	2	3182.299	3248.833
548	4	c1	64	3	2	3182.299	3248.833
549	4	c1	65	2	2	3182.299	3248.833
550	4	c1	64	3	4	3350.604	3415.44
551	4	c1	66	2	4	3350.604	3415.44
552	4	c1	65	2	4	3350.604	3415.44
553	4	c1	69	2	4	3445.373	3509.139
554	4	c1	67	2	4	3445.373	3509.139
555	4	c1	68	2	4	3445.373	3509.139
556	4	c1	71	2	4	3629.689	3696.028
557	4	c1	72	2	4	3629.689	3696.028
558	4	c1	70	2	4	3629.689	3696.028
559	4	d1	42	1	2	317.507	382.212
560	4	d1	41	2	2	317.507	382.212
561	4	d1	40	1	2	317.507	382.212
562	4	d1	43	1	2	600.347	665.45
563	4	d1	44	3	2	600.347	665.45
564	4	d1	45	2	2	600.347	665.45
565	4	d1	49	1	2	900.818	967.716
566	4	d1	50	3	2	900.818	967.716
567	4	d1	51	2	2	900.818	967.716
568	4	d1	63	2	2	2227.435	2291.724
569	4	d1	61	3	2	2227.435	2291.724
570	4	d1	62	2	2	2227.435	2291.724
571	4	d1	69	2	2	3210.006	3274.062
572	4	d1	68	2	2	3210.006	3274.062
573	4	d1	67	2	2	3210.006	3274.062
574	4	d1	72	2	2	3473.428	3538.998
575	4	d1	71	2	2	3473.428	3538.998
576	4	d1	70	2	2	3473.428	3538.998
577	4	e1	39	2	3	366.212	466.715
578	4	e1	40	1	3	466.715	564.031
579	4	e1	45	2	3	665.45	760.874
580	4	e1	47	2	3	760.874	848.521
581	4	e1	51	2	3	967.716	1056.484
582	4	e1	53	2	3	1056.484	1145.743
583	4	e1	39	2	6	1232.27	1283.345
584	4	e1	37	1	6	1283.345	1329.745
585	4	e1	43	1	6	1572.205	1614.38
586	4	e1	47	2	6	1614.38	1661.736
587	4	e1	48	1	6	1918.409	1966.673
588	4	e1	55	1	3	1966.673	2065.968
589	4	e1	58	1	3	2264.892	2352.155
590	4	e1	62	2	3	2352.155	2445.407
591	4	e1	52	1	6	2547.485	2603.105
592	4	e1	53	2	6	2603.105	2650.94
593	4	e1	58	1	6	2885.356	2932.661
594	4	e1	63	2	6	2932.661	2979.238
595	4	e1	65	2	3	3248.833	3347.581
596	4	e1	67	2	3	3347.581	3437.396
597	4	e1	70	2	3	3538.998	3627.718
598	4	e1	65	2	6	3747.187	3800.34
599	4	e1	68	2	6	3848.602	3890.855
600	4	e1	70	2	6	4086.65	4128.527
601	4	f1	38	3	3	366.212	466.715
602	4	f1	41	2	3	466.715	564.031
603	4	f1	44	3	3	665.45	760.874
604	4	f1	48	1	3	760.874	856.596
605	4	f1	50	3	3	967.716	1062.046
606	4	f1	54	1	3	1062.046	1153.753
607	4	f1	38	3	6	1232.27	1285.842
608	4	f1	42	1	6	1285.842	1332.881
609	4	f1	44	3	6	1572.205	1618.923
610	4	f1	51	2	6	1618.923	1666.961
611	4	f1	49	1	6	1918.409	1965.625
612	4	f1	56	3	3	1965.625	2069.123
613	4	f1	59	2	3	2264.892	2362.553
614	4	f1	63	2	3	2362.553	2451.862
615	4	f1	54	1	6	2547.485	2603.468
616	4	f1	57	2	6	2603.468	2650.87
617	4	f1	60	1	6	2885.356	2931.431
618	4	f1	62	2	6	2931.431	2978.977
619	4	f1	64	3	3	3248.833	3350.604
620	4	f1	69	2	3	3350.604	3445.373
621	4	f1	71	2	3	3538.998	3629.689
622	4	f1	66	2	6	3747.187	3800.157
623	4	f1	67	2	6	3848.602	3890.502
624	4	f1	72	2	6	4086.65	4127.81
625	4	g1	37	1	3	366.212	466.715
626	4	g1	42	1	3	466.715	559.732
627	4	g1	43	1	3	665.45	753.559
628	4	g1	46	1	3	753.559	843.73
629	4	g1	49	1	3	967.716	1055.363
630	4	g1	52	1	3	1055.363	1144.131
631	4	g1	41	2	6	1232.27	1286.514
632	4	g1	40	1	6	1286.514	1333.532
633	4	g1	46	1	6	1572.205	1613.482
634	4	g1	45	2	6	1613.482	1660.521
635	4	g1	50	3	6	1918.409	1965.127
636	4	g1	57	2	3	1965.127	2069.958
637	4	g1	60	1	3	2264.892	2361.439
638	4	g1	61	3	3	2361.439	2457.549
639	4	g1	55	1	6	2547.485	2603.267
640	4	g1	56	3	6	2603.267	2650.314
641	4	g1	61	3	6	2885.356	2928.283
642	4	g1	59	2	6	2928.283	2975.685
643	4	g1	66	2	3	3248.833	3347.878
644	4	g1	68	2	3	3347.878	3436.552
645	4	g1	72	2	3	3538.998	3628.813
646	4	g1	64	3	6	3747.187	3801.959
647	4	g1	69	2	6	3848.602	3896.422
648	4	g1	71	2	6	4086.65	4128.725
649	4	a2	41	2	7	1286.514	1588.021
650	4	a2	38	3	7	1286.514	1588.021
651	4	a2	39	2	7	1286.514	1588.021
652	4	a2	44	3	7	1618.923	1917.763
653	4	a2	43	1	7	1618.923	1917.763
654	4	a2	46	1	7	1618.923	1917.763
655	4	a2	48	1	7	1966.673	2267.145
656	4	a2	49	1	7	1966.673	2267.145
657	4	a2	50	3	7	1966.673	2267.145
658	4	a2	40	1	11	2291.843	2623.294
659	4	a2	42	1	11	2291.843	2623.294
660	4	a2	37	1	11	2291.843	2623.294
661	4	a2	53	2	7	2650.94	2960.806
662	4	a2	57	2	7	2650.94	2960.806
663	4	a2	56	3	7	2650.94	2960.806
664	4	a2	58	1	7	2960.806	3263.303
665	4	a2	60	1	7	2960.806	3263.303
666	4	a2	61	3	7	2960.806	3263.303
667	4	a2	63	2	7	3263.303	3572.329
668	4	a2	62	2	7	3263.303	3572.329
669	4	a2	59	2	7	3263.303	3572.329
670	4	a2	48	1	11	3648.413	3996.171
671	4	a2	49	1	11	3648.413	3996.171
672	4	a2	50	3	11	3648.413	3996.171
673	4	a2	69	2	7	3996.171	4290.788
674	4	a2	68	2	7	3996.171	4290.788
675	4	a2	67	2	7	3996.171	4290.788
676	4	a2	71	2	7	4290.788	4587.731
677	4	a2	70	2	7	4290.788	4587.731
678	4	a2	72	2	7	4290.788	4587.731
679	4	a2	58	1	11	5004.752	5336.5
680	4	a2	60	1	11	5004.752	5336.5
681	4	a2	61	3	11	5004.752	5336.5
682	4	a2	63	2	11	5455.652	5795.115
683	4	a2	62	2	11	5455.652	5795.115
684	4	a2	59	2	11	5455.652	5795.115
685	4	a2	64	3	11	5900.239	6231.326
686	4	a2	65	2	11	5900.239	6231.326
687	4	a2	66	2	11	5900.239	6231.326
688	4	a2	69	2	11	6366.737	6700.481
689	4	a2	68	2	11	6366.737	6700.481
690	4	a2	67	2	11	6366.737	6700.481
691	4	a2	71	2	11	6826.84	7159.835
692	4	a2	70	2	11	6826.84	7159.835
693	4	a2	72	2	11	6826.84	7159.835
694	4	b2	40	1	7	1333.532	1635.039
695	4	b2	42	1	7	1333.532	1635.039
696	4	b2	37	1	7	1333.532	1635.039
697	4	b2	51	2	7	1666.961	1965.801
698	4	b2	47	2	7	1666.961	1965.801
699	4	b2	45	2	7	1666.961	1965.801
700	4	b2	41	2	11	2011.072	2354.217
701	4	b2	38	3	11	2011.072	2354.217
702	4	b2	39	2	11	2011.072	2354.217
703	4	b2	54	1	7	2603.468	2901.125
704	4	b2	55	1	7	2603.468	2901.125
705	4	b2	52	1	7	2603.468	2901.125
706	4	b2	44	3	11	2901.125	3241.059
707	4	b2	43	1	11	2901.125	3241.059
708	4	b2	46	1	11	2901.125	3241.059
709	4	b2	51	2	11	3241.059	3587.263
710	4	b2	47	2	11	3241.059	3587.263
711	4	b2	45	2	11	3241.059	3587.263
712	4	b2	64	3	7	3801.959	4110.985
713	4	b2	65	2	7	3801.959	4110.985
714	4	b2	66	2	7	3801.959	4110.985
715	4	b2	54	1	11	4116.687	4464.445
716	4	b2	55	1	11	4116.687	4464.445
717	4	b2	52	1	11	4116.687	4464.445
718	4	b2	53	2	11	4552.729	4890.6
719	4	b2	57	2	11	4552.729	4890.6
720	4	b2	56	3	11	4552.729	4890.6
721	4	c2	41	2	8	1588.021	1652.725
722	4	c2	38	3	8	1588.021	1652.725
723	4	c2	39	2	8	1588.021	1652.725
724	4	c2	44	3	8	1917.763	1982.866
725	4	c2	43	1	8	1917.763	1982.866
726	4	c2	46	1	8	1917.763	1982.866
727	4	c2	51	2	8	1982.866	2049.764
728	4	c2	47	2	8	1982.866	2049.764
729	4	c2	45	2	8	1982.866	2049.764
730	4	c2	40	1	10	2227.554	2291.843
731	4	c2	42	1	10	2227.554	2291.843
732	4	c2	37	1	10	2227.554	2291.843
733	4	c2	44	3	10	2666.743	2730.799
734	4	c2	43	1	10	2666.743	2730.799
735	4	c2	46	1	10	2666.743	2730.799
736	4	c2	54	1	8	2901.125	2966.695
737	4	c2	55	1	8	2901.125	2966.695
738	4	c2	52	1	8	2901.125	2966.695
739	4	c2	51	2	10	3139.968	3204.342
740	4	c2	47	2	10	3139.968	3204.342
741	4	c2	45	2	10	3139.968	3204.342
742	4	c2	58	1	8	3263.303	3327.755
743	4	c2	60	1	8	3263.303	3327.755
744	4	c2	61	3	8	3263.303	3327.755
745	4	c2	63	2	8	3572.329	3635.204
746	4	c2	62	2	8	3572.329	3635.204
747	4	c2	59	2	8	3572.329	3635.204
748	4	c2	54	1	10	4051.855	4116.687
749	4	c2	55	1	10	4051.855	4116.687
750	4	c2	52	1	10	4051.855	4116.687
751	4	c2	69	2	8	4290.788	4355.478
752	4	c2	68	2	8	4290.788	4355.478
753	4	c2	67	2	8	4290.788	4355.478
754	4	c2	53	2	10	4487.565	4552.729
755	4	c2	57	2	10	4487.565	4552.729
756	4	c2	56	3	10	4487.565	4552.729
757	4	c2	71	2	8	4587.731	4652.483
758	4	c2	70	2	8	4587.731	4652.483
759	4	c2	72	2	8	4587.731	4652.483
760	4	c2	58	1	10	4939.966	5004.752
761	4	c2	60	1	10	4939.966	5004.752
762	4	c2	61	3	10	4939.966	5004.752
763	4	c2	63	2	10	5389.118	5455.652
764	4	c2	62	2	10	5389.118	5455.652
765	4	c2	59	2	10	5389.118	5455.652
766	4	c2	64	3	10	5835.403	5900.239
767	4	c2	65	2	10	5835.403	5900.239
768	4	c2	66	2	10	5835.403	5900.239
769	4	c2	69	2	10	6302.97	6366.737
770	4	c2	68	2	10	6302.97	6366.737
771	4	c2	67	2	10	6302.97	6366.737
772	4	c2	71	2	10	6760.501	6826.84
773	4	c2	70	2	10	6760.501	6826.84
774	4	c2	72	2	10	6760.501	6826.84
775	4	d2	40	1	8	1635.039	1699.743
776	4	d2	42	1	8	1635.039	1699.743
777	4	d2	37	1	8	1635.039	1699.743
778	4	d2	41	2	10	1945.968	2011.072
779	4	d2	38	3	10	1945.968	2011.072
780	4	d2	39	2	10	1945.968	2011.072
781	4	d2	48	1	8	2267.145	2334.042
782	4	d2	49	1	8	2267.145	2334.042
783	4	d2	50	3	8	2267.145	2334.042
784	4	d2	53	2	8	2960.806	3025.095
785	4	d2	57	2	8	2960.806	3025.095
786	4	d2	56	3	8	2960.806	3025.095
787	4	d2	48	1	10	3584.358	3648.413
788	4	d2	49	1	10	3584.358	3648.413
789	4	d2	50	3	10	3584.358	3648.413
790	4	d2	64	3	8	4110.985	4176.556
791	4	d2	65	2	8	4110.985	4176.556
792	4	d2	66	2	8	4110.985	4176.556
793	4	e2	39	2	9	1652.725	1753.229
794	4	e2	38	3	9	1753.229	1850.545
795	4	e2	41	2	9	1850.545	1945.968
796	4	e2	37	1	9	1945.968	2041.69
797	4	e2	42	1	9	2041.69	2135.673
798	4	e2	40	1	9	2135.673	2227.554
799	4	e2	46	1	9	2227.554	2324.16
800	4	e2	43	1	9	2324.16	2416.873
801	4	e2	39	2	12	2416.873	2471.622
802	4	e2	38	3	12	2471.622	2519.134
803	4	e2	41	2	12	2519.134	2566.325
804	4	e2	44	3	9	2566.325	2666.743
805	4	e2	37	1	12	2666.743	2721.627
806	4	e2	42	1	12	2721.627	2777.36
807	4	e2	40	1	12	2777.36	2832.035
808	4	e2	45	2	9	2832.035	2936.706
809	4	e2	47	2	9	2936.706	3038.672
810	4	e2	51	2	9	3038.672	3139.968
811	4	e2	50	3	9	3139.968	3236.338
812	4	e2	49	1	9	3236.338	3330.495
813	4	e2	46	1	12	3330.495	3383.648
814	4	e2	43	1	12	3383.648	3436.787
815	4	e2	44	3	12	3436.787	3484.135
816	4	e2	48	1	9	3484.135	3584.358
817	4	e2	52	1	9	3584.358	3684.594
818	4	e2	45	2	12	3684.594	3739.827
819	4	e2	47	2	12	3739.827	3795.579
820	4	e2	51	2	12	3795.579	3850.059
821	4	e2	55	1	9	3850.059	3949.102
822	4	e2	54	1	9	3949.102	4051.855
823	4	e2	50	3	12	4051.855	4105.556
824	4	e2	49	1	12	4105.556	4153.73
825	4	e2	48	1	12	4153.73	4200.138
826	4	e2	56	3	9	4200.138	4301.402
827	4	e2	57	2	9	4301.402	4395.576
828	4	e2	53	2	9	4395.576	4487.565
829	4	e2	52	1	12	4487.565	4542.355
830	4	e2	55	1	12	4542.355	4596.105
831	4	e2	54	1	12	4596.105	4649.601
832	4	e2	61	3	9	4649.601	4749.574
833	4	e2	60	1	9	4749.574	4844.401
834	4	e2	58	1	9	4844.401	4939.966
835	4	e2	56	3	12	4939.966	4993.948
836	4	e2	57	2	12	4993.948	5041.192
837	4	e2	53	2	12	5041.192	5087.548
838	4	e2	59	2	9	5087.548	5189.791
839	4	e2	62	2	9	5189.791	5288.174
840	4	e2	63	2	9	5288.174	5389.118
841	4	e2	61	3	12	5389.118	5444.643
842	4	e2	60	1	12	5444.643	5492.197
843	4	e2	58	1	12	5492.197	5539.139
844	4	e2	66	2	9	5539.139	5642.971
845	4	e2	65	2	9	5642.971	5743.035
846	4	e2	64	3	9	5743.035	5835.403
847	4	e2	59	2	12	5835.403	5890.419
848	4	e2	62	2	12	5890.419	5945.508
849	4	e2	63	2	12	5945.508	6001.13
850	4	e2	67	2	9	6001.13	6100.327
851	4	e2	68	2	9	6100.327	6201.606
852	4	e2	69	2	9	6201.606	6302.97
853	4	e2	66	2	12	6302.97	6355.169
854	4	e2	65	2	12	6355.169	6407.085
855	4	e2	64	3	12	6407.085	6454.927
856	4	e2	72	2	9	6454.927	6557.092
857	4	e2	70	2	9	6557.092	6657.149
858	4	e2	71	2	9	6657.149	6760.501
859	4	e2	67	2	12	6760.501	6813.558
860	4	e2	68	2	12	6813.558	6867.002
861	4	e2	69	2	12	6867.002	6919.708
862	4	e2	72	2	12	7159.835	7212.882
863	4	e2	70	2	12	7212.882	7265.977
864	4	e2	71	2	12	7265.977	7318.611
865	5	a1	75	1	1	8	309.507
866	5	a1	73	2	1	8	309.507
867	5	a1	74	1	1	8	309.507
868	5	a1	81	2	1	309.507	608.347
869	5	a1	80	1	1	309.507	608.347
870	5	a1	78	2	1	309.507	608.347
871	5	a1	87	1	1	608.347	908.818
872	5	a1	86	2	1	608.347	908.818
873	5	a1	85	1	1	608.347	908.818
874	5	a1	79	1	5	908.818	1240.27
875	5	a1	75	1	5	908.818	1240.27
876	5	a1	74	1	5	908.818	1240.27
877	5	a1	84	1	5	1240.27	1580.205
878	5	a1	80	1	5	1240.27	1580.205
879	5	a1	77	1	5	1240.27	1580.205
880	5	a1	87	1	5	1580.205	1926.409
881	5	a1	85	1	5	1580.205	1926.409
882	5	a1	82	1	5	1580.205	1926.409
883	5	a1	99	2	1	1926.409	2235.435
884	5	a1	98	2	1	1926.409	2235.435
885	5	a1	97	2	1	1926.409	2235.435
886	5	a1	93	2	5	2235.435	2583.193
887	5	a1	91	2	5	2235.435	2583.193
888	5	a1	88	2	5	2235.435	2583.193
889	5	a1	99	2	5	2583.193	2921.064
890	5	a1	98	2	5	2583.193	2921.064
891	5	a1	97	2	5	2583.193	2921.064
892	5	a1	105	2	1	2921.064	3218.006
893	5	a1	104	2	1	2921.064	3218.006
894	5	a1	103	2	1	2921.064	3218.006
895	5	a1	102	2	5	3420.714	3752.462
896	5	a1	100	2	5	3420.714	3752.462
897	5	a1	101	2	5	3420.714	3752.462
898	5	a1	107	2	5	3752.462	4091.924
899	5	a1	108	2	5	3752.462	4091.924
900	5	a1	106	2	5	3752.462	4091.924
901	5	b1	79	1	1	24	325.507
902	5	b1	77	1	1	24	325.507
903	5	b1	76	2	1	24	325.507
904	5	b1	83	2	1	325.507	624.347
905	5	b1	84	1	1	325.507	624.347
906	5	b1	82	1	1	325.507	624.347
907	5	b1	90	1	1	624.347	924.818
908	5	b1	88	2	1	624.347	924.818
909	5	b1	89	1	1	624.347	924.818
910	5	b1	78	2	5	924.818	1256.27
911	5	b1	76	2	5	924.818	1256.27
912	5	b1	73	2	5	924.818	1256.27
913	5	b1	86	2	5	1256.27	1596.205
914	5	b1	83	2	5	1256.27	1596.205
915	5	b1	81	2	5	1256.27	1596.205
916	5	b1	93	2	1	1596.205	1898.701
917	5	b1	92	1	1	1596.205	1898.701
918	5	b1	91	2	1	1596.205	1898.701
919	5	b1	96	2	1	1898.701	2207.728
920	5	b1	95	2	1	1898.701	2207.728
921	5	b1	94	2	1	1898.701	2207.728
922	5	b1	92	1	5	2207.728	2555.485
923	5	b1	90	1	5	2207.728	2555.485
924	5	b1	89	1	5	2207.728	2555.485
925	5	b1	95	2	5	2555.485	2893.356
926	5	b1	96	2	5	2555.485	2893.356
927	5	b1	94	2	5	2555.485	2893.356
928	5	b1	102	2	1	2893.356	3190.299
929	5	b1	101	2	1	2893.356	3190.299
930	5	b1	100	2	1	2893.356	3190.299
931	5	b1	108	2	1	3190.299	3481.428
932	5	b1	107	2	1	3190.299	3481.428
933	5	b1	106	2	1	3190.299	3481.428
934	5	b1	103	2	5	3508.861	3848.324
935	5	b1	105	2	5	3508.861	3848.324
936	5	b1	104	2	5	3508.861	3848.324
937	5	c1	75	1	2	309.507	374.212
938	5	c1	73	2	2	309.507	374.212
939	5	c1	74	1	2	309.507	374.212
940	5	c1	75	1	4	474.715	539.819
941	5	c1	73	2	4	474.715	539.819
942	5	c1	74	1	4	474.715	539.819
943	5	c1	77	1	4	572.031	638.928
944	5	c1	76	2	4	572.031	638.928
945	5	c1	79	1	4	572.031	638.928
946	5	c1	83	2	2	638.928	703.217
947	5	c1	84	1	2	638.928	703.217
948	5	c1	82	1	2	638.928	703.217
949	5	c1	81	2	4	767.59	831.646
950	5	c1	80	1	4	767.59	831.646
951	5	c1	78	2	4	767.59	831.646
952	5	c1	82	1	4	855.142	920.712
953	5	c1	83	2	4	855.142	920.712
954	5	c1	84	1	4	855.142	920.712
955	5	c1	90	1	2	924.818	989.192
956	5	c1	88	2	2	924.818	989.192
957	5	c1	89	1	2	924.818	989.192
958	5	c1	87	1	4	1069.887	1134.339
959	5	c1	86	2	4	1069.887	1134.339
960	5	c1	85	1	4	1069.887	1134.339
961	5	c1	90	1	4	1159.145	1222.02
962	5	c1	88	2	4	1159.145	1222.02
963	5	c1	89	1	4	1159.145	1222.02
964	5	c1	93	2	2	1898.701	1963.533
965	5	c1	92	1	2	1898.701	1963.533
966	5	c1	91	2	2	1898.701	1963.533
967	5	c1	93	2	4	2078.21	2142.9
968	5	c1	91	2	4	2078.21	2142.9
969	5	c1	92	1	4	2078.21	2142.9
970	5	c1	96	2	2	2207.728	2272.892
971	5	c1	95	2	2	2207.728	2272.892
972	5	c1	94	2	2	2207.728	2272.892
973	5	c1	95	2	4	2369.002	2433.753
974	5	c1	96	2	4	2369.002	2433.753
975	5	c1	94	2	4	2369.002	2433.753
976	5	c1	99	2	4	2459.743	2524.529
977	5	c1	98	2	4	2459.743	2524.529
978	5	c1	97	2	4	2459.743	2524.529
979	5	c1	102	2	2	3190.299	3256.833
980	5	c1	101	2	2	3190.299	3256.833
981	5	c1	100	2	2	3190.299	3256.833
982	5	c1	102	2	4	3355.878	3420.714
983	5	c1	100	2	4	3355.878	3420.714
984	5	c1	101	2	4	3355.878	3420.714
985	5	c1	103	2	4	3445.094	3508.861
986	5	c1	105	2	4	3445.094	3508.861
987	5	c1	104	2	4	3445.094	3508.861
988	5	c1	107	2	4	3638.278	3704.617
989	5	c1	108	2	4	3638.278	3704.617
990	5	c1	106	2	4	3638.278	3704.617
991	5	d1	79	1	2	325.507	390.212
992	5	d1	77	1	2	325.507	390.212
993	5	d1	76	2	2	325.507	390.212
994	5	d1	81	2	2	608.347	673.45
995	5	d1	80	1	2	608.347	673.45
996	5	d1	78	2	2	608.347	673.45
997	5	d1	87	1	2	908.818	975.716
998	5	d1	86	2	2	908.818	975.716
999	5	d1	85	1	2	908.818	975.716
1000	5	d1	99	2	2	2235.435	2299.724
1001	5	d1	98	2	2	2235.435	2299.724
1002	5	d1	97	2	2	2235.435	2299.724
1003	5	d1	105	2	2	3218.006	3282.062
1004	5	d1	104	2	2	3218.006	3282.062
1005	5	d1	103	2	2	3218.006	3282.062
1006	5	d1	108	2	2	3481.428	3546.998
1007	5	d1	107	2	2	3481.428	3546.998
1008	5	d1	106	2	2	3481.428	3546.998
1009	5	e1	74	1	3	374.212	474.715
1010	5	e1	76	2	3	474.715	572.031
1011	5	e1	78	2	3	673.45	762.417
1012	5	e1	82	1	3	762.417	855.142
1013	5	e1	85	1	3	975.716	1064.484
1014	5	e1	89	1	3	1064.484	1153.743
1015	5	e1	74	1	6	1240.27	1291.345
1016	5	e1	73	2	6	1291.345	1337.745
1017	5	e1	77	1	6	1580.205	1627.244
1018	5	e1	81	2	6	1627.244	1673.962
1019	5	e1	82	1	6	1926.409	1974.447
1020	5	e1	91	2	3	1974.447	2078.21
1021	5	e1	94	2	3	2272.892	2362.873
1022	5	e1	97	2	3	2362.873	2450.73
1023	5	e1	89	1	6	2555.485	2611.105
1024	5	e1	91	2	6	2611.105	2658.94
1025	5	e1	94	2	6	2893.356	2935.716
1026	5	e1	98	2	6	2935.716	2977.763
1027	5	e1	100	2	3	3256.833	3355.878
1028	5	e1	104	2	3	3355.878	3444.552
1029	5	e1	106	2	3	3546.998	3636.813
1030	5	e1	101	2	6	3752.462	3805.149
1031	5	e1	104	2	6	3848.324	3890.589
1032	5	e1	106	2	6	4091.924	4134.178
1033	5	f1	73	2	3	374.212	474.715
1034	5	f1	77	1	3	474.715	572.031
1035	5	f1	80	1	3	673.45	762.417
1036	5	f1	84	1	3	762.417	849.457
1037	5	f1	86	2	3	975.716	1069.887
1038	5	f1	88	2	3	1069.887	1159.145
1039	5	f1	75	1	6	1240.27	1293.382
1040	5	f1	78	2	6	1293.382	1339.782
1041	5	f1	80	1	6	1580.205	1627.244
1042	5	f1	83	2	6	1627.244	1673.962
1043	5	f1	85	1	6	1926.409	1974.447
1044	5	f1	92	1	3	1974.447	2076.148
1045	5	f1	95	2	3	2272.892	2369.002
1046	5	f1	99	2	3	2369.002	2459.743
1047	5	f1	90	1	6	2555.485	2609.929
1048	5	f1	88	2	6	2609.929	2658.296
1049	5	f1	96	2	6	2893.356	2935.167
1050	5	f1	97	2	6	2935.167	2976.983
1051	5	f1	101	2	3	3256.833	3353.865
1052	5	f1	103	2	3	3353.865	3445.094
1053	5	f1	107	2	3	3546.998	3638.278
1054	5	f1	100	2	6	3752.462	3804.851
1055	5	f1	105	2	6	3848.324	3890.914
1056	5	f1	108	2	6	4091.924	4133.999
1057	5	g1	75	1	3	374.212	474.715
1058	5	g1	79	1	3	474.715	567.732
1059	5	g1	81	2	3	673.45	767.59
1060	5	g1	83	2	3	767.59	854.63
1061	5	g1	87	1	3	975.716	1069.887
1062	5	g1	90	1	3	1069.887	1159.145
1063	5	g1	79	1	6	1240.27	1291.345
1064	5	g1	76	2	6	1291.345	1337.745
1065	5	g1	84	1	6	1580.205	1627.244
1066	5	g1	86	2	6	1627.244	1673.962
1067	5	g1	87	1	6	1926.409	1974.447
1068	5	g1	93	2	3	1974.447	2078.21
1069	5	g1	96	2	3	2272.892	2362.873
1070	5	g1	98	2	3	2362.873	2450.73
1071	5	g1	92	1	6	2555.485	2611.105
1072	5	g1	93	2	6	2611.105	2658.94
1073	5	g1	95	2	6	2893.356	2935.716
1074	5	g1	99	2	6	2935.716	2977.763
1075	5	g1	102	2	3	3256.833	3355.878
1076	5	g1	105	2	3	3355.878	3444.552
1077	5	g1	108	2	3	3546.998	3636.813
1078	5	g1	102	2	6	3752.462	3805.149
1079	5	g1	103	2	6	3848.324	3890.589
1080	5	g1	107	2	6	4091.924	4134.178
1081	5	a2	75	1	7	1293.382	1594.889
1082	5	a2	79	1	7	1293.382	1594.889
1083	5	a2	74	1	7	1293.382	1594.889
1084	5	a2	84	1	7	1627.244	1926.084
1085	5	a2	80	1	7	1627.244	1926.084
1086	5	a2	77	1	7	1627.244	1926.084
1087	5	a2	87	1	7	1974.447	2274.919
1088	5	a2	85	1	7	1974.447	2274.919
1089	5	a2	82	1	7	1974.447	2274.919
1090	5	a2	78	2	11	2311.453	2642.905
1091	5	a2	76	2	11	2311.453	2642.905
1092	5	a2	73	2	11	2311.453	2642.905
1093	5	a2	93	2	7	2658.94	2968.806
1094	5	a2	91	2	7	2658.94	2968.806
1095	5	a2	88	2	7	2658.94	2968.806
1096	5	a2	95	2	7	2968.806	3271.303
1097	5	a2	94	2	7	2968.806	3271.303
1098	5	a2	96	2	7	2968.806	3271.303
1099	5	a2	99	2	7	3271.303	3580.329
1100	5	a2	98	2	7	3271.303	3580.329
1101	5	a2	97	2	7	3271.303	3580.329
1102	5	a2	87	1	11	3671.399	4019.156
1103	5	a2	85	1	11	3671.399	4019.156
1104	5	a2	82	1	11	3671.399	4019.156
1105	5	a2	105	2	7	4019.156	4313.774
1106	5	a2	103	2	7	4019.156	4313.774
1107	5	a2	104	2	7	4019.156	4313.774
1108	5	a2	92	1	11	4313.774	4652.256
1109	5	a2	89	1	11	4313.774	4652.256
1110	5	a2	90	1	11	4313.774	4652.256
1111	5	a2	95	2	11	5072.526	5404.274
1112	5	a2	94	2	11	5072.526	5404.274
1113	5	a2	96	2	11	5072.526	5404.274
1114	5	a2	99	2	11	5528.445	5867.907
1115	5	a2	98	2	11	5528.445	5867.907
1116	5	a2	97	2	11	5528.445	5867.907
1117	5	a2	102	2	11	5986.528	6317.614
1118	5	a2	101	2	11	5986.528	6317.614
1119	5	a2	100	2	11	5986.528	6317.614
1120	5	a2	105	2	11	6444.166	6777.909
1121	5	a2	103	2	11	6444.166	6777.909
1122	5	a2	104	2	11	6444.166	6777.909
1123	5	a2	107	2	11	6898.372	7231.366
1124	5	a2	106	2	11	6898.372	7231.366
1125	5	a2	108	2	11	6898.372	7231.366
1126	5	b2	78	2	7	1339.782	1641.289
1127	5	b2	76	2	7	1339.782	1641.289
1128	5	b2	73	2	7	1339.782	1641.289
1129	5	b2	86	2	7	1673.962	1972.802
1130	5	b2	83	2	7	1673.962	1972.802
1131	5	b2	81	2	7	1673.962	1972.802
1132	5	b2	75	1	11	2031.635	2374.78
1133	5	b2	79	1	11	2031.635	2374.78
1134	5	b2	74	1	11	2031.635	2374.78
1135	5	b2	92	1	7	2611.105	2908.761
1136	5	b2	89	1	7	2611.105	2908.761
1137	5	b2	90	1	7	2611.105	2908.761
1138	5	b2	84	1	11	2908.761	3248.696
1139	5	b2	80	1	11	2908.761	3248.696
1140	5	b2	77	1	11	2908.761	3248.696
1141	5	b2	86	2	11	3248.696	3594.9
1142	5	b2	83	2	11	3248.696	3594.9
1143	5	b2	81	2	11	3248.696	3594.9
1144	5	b2	102	2	7	3805.149	4114.175
1145	5	b2	101	2	7	3805.149	4114.175
1146	5	b2	100	2	7	3805.149	4114.175
1147	5	b2	107	2	7	4134.178	4436.079
1148	5	b2	106	2	7	4134.178	4436.079
1149	5	b2	108	2	7	4134.178	4436.079
1150	5	b2	93	2	11	4604.489	4942.36
1151	5	b2	91	2	11	4604.489	4942.36
1152	5	b2	88	2	11	4604.489	4942.36
1153	5	c2	75	1	8	1594.889	1659.594
1154	5	c2	79	1	8	1594.889	1659.594
1155	5	c2	74	1	8	1594.889	1659.594
1156	5	c2	84	1	8	1926.084	1991.187
1157	5	c2	80	1	8	1926.084	1991.187
1158	5	c2	77	1	8	1926.084	1991.187
1159	5	c2	86	2	8	1991.187	2058.084
1160	5	c2	83	2	8	1991.187	2058.084
1161	5	c2	81	2	8	1991.187	2058.084
1162	5	c2	78	2	10	2247.164	2311.453
1163	5	c2	76	2	10	2247.164	2311.453
1164	5	c2	73	2	10	2247.164	2311.453
1165	5	c2	84	1	10	2695.116	2759.172
1166	5	c2	80	1	10	2695.116	2759.172
1167	5	c2	77	1	10	2695.116	2759.172
1168	5	c2	92	1	8	2908.761	2974.332
1169	5	c2	89	1	8	2908.761	2974.332
1170	5	c2	90	1	8	2908.761	2974.332
1171	5	c2	86	2	10	3157.921	3222.295
1172	5	c2	83	2	10	3157.921	3222.295
1173	5	c2	81	2	10	3157.921	3222.295
1174	5	c2	95	2	8	3271.303	3335.755
1175	5	c2	94	2	8	3271.303	3335.755
1176	5	c2	96	2	8	3271.303	3335.755
1177	5	c2	99	2	8	3580.329	3643.204
1178	5	c2	98	2	8	3580.329	3643.204
1179	5	c2	97	2	8	3580.329	3643.204
1180	5	c2	92	1	10	4077.517	4142.35
1181	5	c2	89	1	10	4077.517	4142.35
1182	5	c2	90	1	10	4077.517	4142.35
1183	5	c2	105	2	8	4313.774	4378.464
1184	5	c2	103	2	8	4313.774	4378.464
1185	5	c2	104	2	8	4313.774	4378.464
1186	5	c2	107	2	8	4436.079	4501.243
1187	5	c2	106	2	8	4436.079	4501.243
1188	5	c2	108	2	8	4436.079	4501.243
1189	5	c2	93	2	10	4539.737	4604.489
1190	5	c2	91	2	10	4539.737	4604.489
1191	5	c2	88	2	10	4539.737	4604.489
1192	5	c2	95	2	10	5007.74	5072.526
1193	5	c2	94	2	10	5007.74	5072.526
1194	5	c2	96	2	10	5007.74	5072.526
1195	5	c2	99	2	10	5461.91	5528.445
1196	5	c2	98	2	10	5461.91	5528.445
1197	5	c2	97	2	10	5461.91	5528.445
1198	5	c2	102	2	10	5921.692	5986.528
1199	5	c2	101	2	10	5921.692	5986.528
1200	5	c2	100	2	10	5921.692	5986.528
1201	5	c2	105	2	10	6380.399	6444.166
1202	5	c2	103	2	10	6380.399	6444.166
1203	5	c2	104	2	10	6380.399	6444.166
1204	5	c2	107	2	10	6832.033	6898.372
1205	5	c2	106	2	10	6832.033	6898.372
1206	5	c2	108	2	10	6832.033	6898.372
1207	5	d2	78	2	8	1641.289	1705.994
1208	5	d2	76	2	8	1641.289	1705.994
1209	5	d2	73	2	8	1641.289	1705.994
1210	5	d2	75	1	10	1966.531	2031.635
1211	5	d2	79	1	10	1966.531	2031.635
1212	5	d2	74	1	10	1966.531	2031.635
1213	5	d2	87	1	8	2274.919	2341.816
1214	5	d2	85	1	8	2274.919	2341.816
1215	5	d2	82	1	8	2274.919	2341.816
1216	5	d2	93	2	8	2968.806	3033.095
1217	5	d2	91	2	8	2968.806	3033.095
1218	5	d2	88	2	8	2968.806	3033.095
1219	5	d2	87	1	10	3607.343	3671.399
1220	5	d2	85	1	10	3607.343	3671.399
1221	5	d2	82	1	10	3607.343	3671.399
1222	5	d2	102	2	8	4114.175	4179.745
1223	5	d2	101	2	8	4114.175	4179.745
1224	5	d2	100	2	8	4114.175	4179.745
1225	5	e2	74	1	9	1659.594	1760.097
1226	5	e2	79	1	9	1760.097	1865.073
1227	5	e2	75	1	9	1865.073	1966.531
1228	5	e2	73	2	9	1966.531	2059.257
1229	5	e2	76	2	9	2059.257	2154.574
1230	5	e2	78	2	9	2154.574	2247.164
1231	5	e2	77	1	9	2247.164	2341.614
1232	5	e2	80	1	9	2341.614	2435.412
1233	5	e2	74	1	12	2435.412	2488.416
1234	5	e2	79	1	12	2488.416	2540.623
1235	5	e2	75	1	12	2540.623	2594.262
1236	5	e2	84	1	9	2594.262	2695.116
1237	5	e2	73	2	12	2695.116	2750.406
1238	5	e2	76	2	12	2750.406	2805.306
1239	5	e2	78	2	12	2805.306	2859.611
1240	5	e2	81	2	9	2859.611	2960.82
1241	5	e2	83	2	9	2960.82	3061.037
1242	5	e2	86	2	9	3061.037	3157.921
1243	5	e2	82	1	9	3157.921	3252.655
1244	5	e2	77	1	12	3252.655	3305.521
1245	5	e2	80	1	12	3305.521	3358.138
1246	5	e2	84	1	12	3358.138	3410.777
1247	5	e2	85	1	9	3410.777	3508.697
1248	5	e2	87	1	9	3508.697	3607.343
1249	5	e2	81	2	12	3607.343	3661.232
1250	5	e2	83	2	12	3661.232	3716.273
1251	5	e2	86	2	12	3716.273	3771.121
1252	5	e2	90	1	9	3771.121	3875.869
1253	5	e2	89	1	9	3875.869	3977.549
1254	5	e2	92	1	9	3977.549	4077.517
1255	5	e2	82	1	12	4077.517	4130.113
1256	5	e2	85	1	12	4130.113	4181.6
1257	5	e2	87	1	12	4181.6	4234.567
1258	5	e2	88	2	9	4234.567	4335.815
1259	5	e2	91	2	9	4335.815	4438.812
1260	5	e2	93	2	9	4438.812	4539.737
1261	5	e2	96	2	9	4539.737	4642.413
1262	5	e2	94	2	9	4642.413	4742.811
1263	5	e2	90	1	12	4742.811	4797.136
1264	5	e2	89	1	12	4797.136	4851.63
1265	5	e2	92	1	12	4851.63	4905.983
1266	5	e2	95	2	9	4905.983	5007.74
1267	5	e2	88	2	12	5007.74	5061.008
1268	5	e2	91	2	12	5061.008	5113.53
1269	5	e2	93	2	12	5113.53	5165.956
1270	5	e2	97	2	9	5165.956	5266.676
1271	5	e2	98	2	9	5266.676	5363.21
1272	5	e2	99	2	9	5363.21	5461.91
1273	5	e2	96	2	12	5461.91	5514.065
1274	5	e2	94	2	12	5514.065	5566.094
1275	5	e2	95	2	12	5566.094	5619.005
1276	5	e2	100	2	9	5619.005	5720.136
1277	5	e2	101	2	9	5720.136	5819.697
1278	5	e2	102	2	9	5819.697	5921.692
1279	5	e2	97	2	12	5921.692	5973.968
1280	5	e2	98	2	12	5973.968	6025.469
1281	5	e2	99	2	12	6025.469	6078.472
1282	5	e2	104	2	9	6078.472	6177.157
1283	5	e2	103	2	9	6177.157	6279.322
1284	5	e2	105	2	9	6279.322	6380.399
1285	5	e2	100	2	12	6380.399	6432.941
1286	5	e2	101	2	12	6432.941	6485.754
1287	5	e2	102	2	12	6485.754	6537.58
1288	5	e2	108	2	9	6537.58	6635.668
1289	5	e2	106	2	9	6635.668	6734.834
1290	5	e2	107	2	9	6734.834	6832.033
1291	5	e2	104	2	12	6832.033	6885.163
1292	5	e2	103	2	12	6885.163	6939.21
1293	5	e2	105	2	12	6939.21	6991.983
1294	5	e2	108	2	12	7231.366	7285.211
1295	5	e2	106	2	12	7285.211	7338.516
1296	5	e2	107	2	12	7338.516	7391.519
1297	6	a1	111	1	1	8	309.507
1298	6	a1	109	2	1	8	309.507
1299	6	a1	110	1	1	8	309.507
1300	6	a1	117	2	1	309.507	608.347
1301	6	a1	116	1	1	309.507	608.347
1302	6	a1	114	2	1	309.507	608.347
1303	6	a1	123	1	1	608.347	908.818
1304	6	a1	122	2	1	608.347	908.818
1305	6	a1	121	1	1	608.347	908.818
1306	6	a1	115	1	5	908.818	1240.27
1307	6	a1	111	1	5	908.818	1240.27
1308	6	a1	110	1	5	908.818	1240.27
1309	6	a1	120	1	5	1240.27	1580.205
1310	6	a1	116	1	5	1240.27	1580.205
1311	6	a1	113	1	5	1240.27	1580.205
1312	6	a1	123	1	5	1580.205	1926.409
1313	6	a1	121	1	5	1580.205	1926.409
1314	6	a1	118	1	5	1580.205	1926.409
1315	6	b1	115	1	1	24	325.507
1316	6	b1	113	1	1	24	325.507
1317	6	b1	112	2	1	24	325.507
1318	6	b1	119	2	1	325.507	624.347
1319	6	b1	120	1	1	325.507	624.347
1320	6	b1	118	1	1	325.507	624.347
1321	6	b1	126	1	1	624.347	924.818
1322	6	b1	125	1	1	624.347	924.818
1323	6	b1	124	1	1	624.347	924.818
1324	6	b1	114	2	5	924.818	1256.27
1325	6	b1	112	2	5	924.818	1256.27
1326	6	b1	109	2	5	924.818	1256.27
1327	6	b1	122	2	5	1256.27	1596.205
1328	6	b1	119	2	5	1256.27	1596.205
1329	6	b1	117	2	5	1256.27	1596.205
1330	6	b1	125	1	5	1596.205	1942.409
1331	6	b1	126	1	5	1596.205	1942.409
1332	6	b1	124	1	5	1596.205	1942.409
1333	6	c1	111	1	2	309.507	374.212
1334	6	c1	109	2	2	309.507	374.212
1335	6	c1	110	1	2	309.507	374.212
1336	6	c1	109	2	4	474.715	539.819
1337	6	c1	111	1	4	474.715	539.819
1338	6	c1	110	1	4	474.715	539.819
1339	6	c1	113	1	4	572.031	638.928
1340	6	c1	112	2	4	572.031	638.928
1341	6	c1	115	1	4	572.031	638.928
1342	6	c1	119	2	2	638.928	703.217
1343	6	c1	120	1	2	638.928	703.217
1344	6	c1	118	1	2	638.928	703.217
1345	6	c1	117	2	4	767.59	831.646
1346	6	c1	116	1	4	767.59	831.646
1347	6	c1	114	2	4	767.59	831.646
1348	6	c1	118	1	4	855.142	920.712
1349	6	c1	119	2	4	855.142	920.712
1350	6	c1	120	1	4	855.142	920.712
1351	6	c1	126	1	2	924.818	989.192
1352	6	c1	125	1	2	924.818	989.192
1353	6	c1	124	1	2	924.818	989.192
1354	6	c1	122	2	4	1069.887	1134.339
1355	6	c1	123	1	4	1069.887	1134.339
1356	6	c1	121	1	4	1069.887	1134.339
1357	6	c1	125	1	4	1162.671	1225.545
1358	6	c1	126	1	4	1162.671	1225.545
1359	6	c1	124	1	4	1162.671	1225.545
1360	6	d1	115	1	2	325.507	390.212
1361	6	d1	113	1	2	325.507	390.212
1362	6	d1	112	2	2	325.507	390.212
1363	6	d1	117	2	2	608.347	673.45
1364	6	d1	116	1	2	608.347	673.45
1365	6	d1	114	2	2	608.347	673.45
1366	6	d1	123	1	2	908.818	975.716
1367	6	d1	122	2	2	908.818	975.716
1368	6	d1	121	1	2	908.818	975.716
1369	6	e1	110	1	3	374.212	474.715
1370	6	e1	112	2	3	474.715	572.031
1371	6	e1	114	2	3	673.45	762.417
1372	6	e1	118	1	3	762.417	855.142
1373	6	e1	121	1	3	975.716	1064.484
1374	6	e1	124	1	3	1064.484	1153.743
1375	6	e1	110	1	6	1240.27	1291.345
1376	6	e1	109	2	6	1291.345	1337.745
1377	6	e1	113	1	6	1580.205	1627.244
1378	6	e1	117	2	6	1627.244	1673.962
1379	6	e1	118	1	6	1926.409	1974.447
1380	6	e1	126	1	6	1974.447	2016.864
1381	6	f1	109	2	3	374.212	474.715
1382	6	f1	113	1	3	474.715	572.031
1383	6	f1	116	1	3	673.45	762.417
1384	6	f1	120	1	3	762.417	849.457
1385	6	f1	122	2	3	975.716	1069.887
1386	6	f1	125	1	3	1069.887	1162.671
1387	6	f1	111	1	6	1240.27	1292.369
1388	6	f1	114	2	6	1292.369	1339.071
1389	6	f1	116	1	6	1580.205	1627.496
1390	6	f1	122	2	6	1627.496	1675.007
1391	6	f1	121	1	6	1926.409	1973.599
1392	6	f1	124	1	6	1973.599	2015.661
1393	6	g1	111	1	3	374.212	474.715
1394	6	g1	115	1	3	474.715	567.732
1395	6	g1	117	2	3	673.45	767.59
1396	6	g1	119	2	3	767.59	854.63
1397	6	g1	123	1	3	975.716	1069.887
1398	6	g1	126	1	3	1069.887	1159.145
1399	6	g1	115	1	6	1240.27	1291.345
1400	6	g1	112	2	6	1291.345	1337.745
1401	6	g1	120	1	6	1580.205	1627.244
1402	6	g1	119	2	6	1627.244	1673.962
1403	6	g1	123	1	6	1926.409	1974.447
1404	6	g1	125	1	6	1974.447	2016.864
1405	6	a2	111	1	7	1292.369	1593.876
1406	6	a2	115	1	7	1292.369	1593.876
1407	6	a2	110	1	7	1292.369	1593.876
1408	6	a2	116	1	7	1627.496	1926.336
1409	6	a2	120	1	7	1627.496	1926.336
1410	6	a2	113	1	7	1627.496	1926.336
1411	6	a2	123	1	7	1974.447	2274.919
1412	6	a2	118	1	7	1974.447	2274.919
1413	6	a2	121	1	7	1974.447	2274.919
1414	6	a2	111	1	11	2274.919	2606.371
1415	6	a2	115	1	11	2274.919	2606.371
1416	6	a2	110	1	11	2274.919	2606.371
1417	6	a2	116	1	11	2606.371	2946.305
1418	6	a2	120	1	11	2606.371	2946.305
1419	6	a2	113	1	11	2606.371	2946.305
1420	6	a2	122	2	11	3360.969	3707.173
1421	6	a2	119	2	11	3360.969	3707.173
1422	6	a2	117	2	11	3360.969	3707.173
1423	6	a2	125	1	11	4093.132	4422.064
1424	6	a2	126	1	11	4093.132	4422.064
1425	6	a2	124	1	11	4093.132	4422.064
1426	6	b2	114	2	7	1339.071	1640.578
1427	6	b2	112	2	7	1339.071	1640.578
1428	6	b2	109	2	7	1339.071	1640.578
1429	6	b2	122	2	7	1675.007	1973.847
1430	6	b2	119	2	7	1675.007	1973.847
1431	6	b2	117	2	7	1675.007	1973.847
1432	6	b2	125	1	7	2016.864	2317.335
1433	6	b2	126	1	7	2016.864	2317.335
1434	6	b2	124	1	7	2016.864	2317.335
1435	6	b2	114	2	11	2317.335	2648.787
1436	6	b2	112	2	11	2317.335	2648.787
1437	6	b2	109	2	11	2317.335	2648.787
1438	6	b2	123	1	11	3644.096	3984.03
1439	6	b2	118	1	11	3644.096	3984.03
1440	6	b2	121	1	11	3644.096	3984.03
1441	6	c2	111	1	8	1593.876	1658.58
1442	6	c2	115	1	8	1593.876	1658.58
1443	6	c2	110	1	8	1593.876	1658.58
1444	6	c2	116	1	8	1926.336	1991.439
1445	6	c2	120	1	8	1926.336	1991.439
1446	6	c2	113	1	8	1926.336	1991.439
1447	6	c2	122	2	8	1991.439	2058.336
1448	6	c2	119	2	8	1991.439	2058.336
1449	6	c2	117	2	8	1991.439	2058.336
1450	6	c2	114	2	10	2246.151	2310.44
1451	6	c2	112	2	10	2246.151	2310.44
1452	6	c2	109	2	10	2246.151	2310.44
1453	6	c2	125	1	8	2317.335	2381.391
1454	6	c2	126	1	8	2317.335	2381.391
1455	6	c2	124	1	8	2317.335	2381.391
1456	6	c2	116	1	10	2529.447	2595.018
1457	6	c2	120	1	10	2529.447	2595.018
1458	6	c2	113	1	10	2529.447	2595.018
1459	6	c2	122	2	10	3296.596	3360.969
1460	6	c2	119	2	10	3296.596	3360.969
1461	6	c2	117	2	10	3296.596	3360.969
1462	6	c2	123	1	10	3579.643	3644.096
1463	6	c2	118	1	10	3579.643	3644.096
1464	6	c2	121	1	10	3579.643	3644.096
1465	6	c2	125	1	10	4030.258	4093.132
1466	6	c2	126	1	10	4030.258	4093.132
1467	6	c2	124	1	10	4030.258	4093.132
1468	6	d2	114	2	8	1640.578	1705.283
1469	6	d2	112	2	8	1640.578	1705.283
1470	6	d2	109	2	8	1640.578	1705.283
1471	6	d2	111	1	10	1965.518	2030.622
1472	6	d2	115	1	10	1965.518	2030.622
1473	6	d2	110	1	10	1965.518	2030.622
1474	6	d2	123	1	8	2274.919	2341.816
1475	6	d2	118	1	8	2274.919	2341.816
1476	6	d2	121	1	8	2274.919	2341.816
1477	6	e2	110	1	9	1658.58	1759.084
1478	6	e2	115	1	9	1759.084	1864.06
1479	6	e2	111	1	9	1864.06	1965.518
1480	6	e2	109	2	9	1965.518	2058.244
1481	6	e2	112	2	9	2058.244	2153.561
1482	6	e2	114	2	9	2153.561	2246.151
1483	6	e2	113	1	9	2246.151	2340.601
1484	6	e2	120	1	9	2340.601	2434.399
1485	6	e2	116	1	9	2434.399	2529.447
1486	6	e2	117	2	9	2529.447	2623.251
1487	6	e2	110	1	12	2623.251	2678.988
1488	6	e2	115	1	12	2678.988	2734.385
1489	6	e2	111	1	12	2734.385	2790.065
1490	6	e2	109	2	12	2790.065	2837.408
1491	6	e2	112	2	12	2837.408	2884.156
1492	6	e2	114	2	12	2884.156	2931.777
1493	6	e2	119	2	9	2931.777	3032.773
1494	6	e2	113	1	12	3032.773	3086.688
1495	6	e2	120	1	12	3086.688	3140.904
1496	6	e2	116	1	12	3140.904	3195.603
1497	6	e2	122	2	9	3195.603	3296.596
1498	6	e2	121	1	9	3296.596	3393.474
1499	6	e2	118	1	9	3393.474	3486.196
1500	6	e2	123	1	9	3486.196	3579.643
1501	6	e2	124	1	9	3579.643	3672.69
1502	6	e2	126	1	9	3672.69	3765.749
1503	6	e2	117	2	12	3765.749	3820.983
1504	6	e2	119	2	12	3820.983	3876.734
1505	6	e2	122	2	12	3876.734	3931.214
1506	6	e2	125	1	9	3931.214	4030.258
1507	6	e2	121	1	12	4030.258	4082.854
1508	6	e2	118	1	12	4082.854	4134.341
1509	6	e2	123	1	12	4134.341	4187.308
1510	6	e2	124	1	12	4422.064	4474.276
1511	6	e2	126	1	12	4474.276	4526.711
1512	6	e2	125	1	12	4526.711	4579.03
1513	7	a1	129	1	1	16	317.507
1514	7	a1	128	1	1	16	317.507
1515	7	a1	127	1	1	16	317.507
1516	7	a1	135	1	1	317.507	616.347
1517	7	a1	134	1	1	317.507	616.347
1518	7	a1	133	1	1	317.507	616.347
1519	7	a1	128	1	5	616.347	959.492
1520	7	a1	129	1	5	616.347	959.492
1521	7	a1	127	1	5	616.347	959.492
1522	7	a1	134	1	5	959.492	1290.944
1523	7	a1	135	1	5	959.492	1290.944
1524	7	a1	133	1	5	959.492	1290.944
1525	7	a1	140	1	5	1290.944	1630.878
1526	7	a1	141	1	5	1290.944	1630.878
1527	7	a1	139	1	5	1290.944	1630.878
1528	7	a1	143	1	5	2141.314	2487.518
1529	7	a1	144	1	5	2141.314	2487.518
1530	7	a1	142	1	5	2141.314	2487.518
1531	7	b1	132	1	1	40	341.507
1532	7	b1	131	1	1	40	341.507
1533	7	b1	130	1	1	40	341.507
1534	7	b1	138	1	1	341.507	640.347
1535	7	b1	137	1	1	341.507	640.347
1536	7	b1	136	1	1	341.507	640.347
1537	7	b1	141	1	1	640.347	940.818
1538	7	b1	140	1	1	640.347	940.818
1539	7	b1	139	1	1	640.347	940.818
1540	7	b1	131	1	5	940.818	1272.27
1541	7	b1	132	1	5	940.818	1272.27
1542	7	b1	130	1	5	940.818	1272.27
1543	7	b1	137	1	5	1272.27	1612.205
1544	7	b1	138	1	5	1272.27	1612.205
1545	7	b1	136	1	5	1272.27	1612.205
1546	7	b1	144	1	1	1612.205	1914.701
1547	7	b1	143	1	1	1612.205	1914.701
1548	7	b1	142	1	1	1612.205	1914.701
1549	7	c1	129	1	2	317.507	382.212
1550	7	c1	128	1	2	317.507	382.212
1551	7	c1	127	1	2	317.507	382.212
1552	7	c1	128	1	4	482.715	547.819
1553	7	c1	129	1	4	482.715	547.819
1554	7	c1	127	1	4	482.715	547.819
1555	7	c1	131	1	4	575.732	642.63
1556	7	c1	132	1	4	575.732	642.63
1557	7	c1	130	1	4	575.732	642.63
1558	7	c1	138	1	2	642.63	706.918
1559	7	c1	137	1	2	642.63	706.918
1560	7	c1	136	1	2	642.63	706.918
1561	7	c1	134	1	4	769.559	833.615
1562	7	c1	135	1	4	769.559	833.615
1563	7	c1	133	1	4	769.559	833.615
1564	7	c1	137	1	4	859.73	925.3
1565	7	c1	138	1	4	859.73	925.3
1566	7	c1	136	1	4	859.73	925.3
1567	7	c1	141	1	2	940.818	1005.192
1568	7	c1	140	1	2	940.818	1005.192
1569	7	c1	139	1	2	940.818	1005.192
1570	7	c1	140	1	4	1111.061	1175.514
1571	7	c1	141	1	4	1111.061	1175.514
1572	7	c1	139	1	4	1111.061	1175.514
1573	7	c1	144	1	2	1914.701	1977.575
1574	7	c1	143	1	2	1914.701	1977.575
1575	7	c1	142	1	2	1914.701	1977.575
1576	7	c1	143	1	4	2076.482	2141.314
1577	7	c1	144	1	4	2076.482	2141.314
1578	7	c1	142	1	4	2076.482	2141.314
1579	7	d1	132	1	2	341.507	406.212
1580	7	d1	131	1	2	341.507	406.212
1581	7	d1	130	1	2	341.507	406.212
1582	7	d1	135	1	2	616.347	681.45
1583	7	d1	134	1	2	616.347	681.45
1584	7	d1	133	1	2	616.347	681.45
1585	7	e1	127	1	3	382.212	482.715
1586	7	e1	130	1	3	482.715	575.732
1587	7	e1	133	1	3	681.45	769.559
1588	7	e1	136	1	3	769.559	859.73
1589	7	e1	127	1	6	959.492	1011.66
1590	7	e1	139	1	3	1011.66	1111.061
1591	7	e1	130	1	6	1272.27	1323.345
1592	7	e1	133	1	6	1323.345	1365.176
1593	7	e1	136	1	6	1612.205	1653.798
1594	7	e1	139	1	6	1653.798	1695.818
1595	7	e1	142	1	3	1977.575	2076.482
1596	7	e1	142	1	6	2487.518	2541.056
1597	7	f1	128	1	3	382.212	482.715
1598	7	f1	131	1	3	482.715	575.732
1599	7	f1	134	1	3	681.45	769.559
1600	7	f1	137	1	3	769.559	859.73
1601	7	f1	129	1	6	959.492	1011.66
1602	7	f1	140	1	3	1011.66	1111.061
1603	7	f1	132	1	6	1272.27	1323.345
1604	7	f1	135	1	6	1323.345	1365.176
1605	7	f1	138	1	6	1612.205	1653.798
1606	7	f1	141	1	6	1653.798	1695.818
1607	7	f1	143	1	3	1977.575	2076.482
1608	7	f1	144	1	6	2487.518	2541.056
1609	7	g1	129	1	3	382.212	482.715
1610	7	g1	132	1	3	482.715	575.732
1611	7	g1	135	1	3	681.45	769.559
1612	7	g1	138	1	3	769.559	859.73
1613	7	g1	128	1	6	959.492	1011.66
1614	7	g1	141	1	3	1011.66	1111.061
1615	7	g1	131	1	6	1272.27	1323.345
1616	7	g1	134	1	6	1323.345	1365.176
1617	7	g1	137	1	6	1612.205	1653.798
1618	7	g1	140	1	6	1653.798	1695.818
1619	7	g1	144	1	3	1977.575	2076.482
1620	7	g1	143	1	6	2487.518	2541.056
1621	7	a2	129	1	7	1011.66	1313.167
1622	7	a2	128	1	7	1011.66	1313.167
1623	7	a2	127	1	7	1011.66	1313.167
1624	7	a2	132	1	7	1323.345	1622.185
1625	7	a2	131	1	7	1323.345	1622.185
1626	7	a2	130	1	7	1323.345	1622.185
1627	7	a2	138	1	7	1653.798	1954.27
1628	7	a2	137	1	7	1653.798	1954.27
1629	7	a2	136	1	7	1653.798	1954.27
1630	7	a2	129	1	11	1954.27	2285.721
1631	7	a2	128	1	11	1954.27	2285.721
1632	7	a2	127	1	11	1954.27	2285.721
1633	7	a2	135	1	11	2356.226	2696.161
1634	7	a2	134	1	11	2356.226	2696.161
1635	7	a2	133	1	11	2356.226	2696.161
1636	7	a2	138	1	11	3129.312	3475.516
1637	7	a2	137	1	11	3129.312	3475.516
1638	7	a2	136	1	11	3129.312	3475.516
1639	7	a2	144	1	11	3885.727	4214.66
1640	7	a2	143	1	11	3885.727	4214.66
1641	7	a2	142	1	11	3885.727	4214.66
1642	7	b2	135	1	7	1365.176	1666.683
1643	7	b2	134	1	7	1365.176	1666.683
1644	7	b2	133	1	7	1365.176	1666.683
1645	7	b2	141	1	7	1695.818	1994.658
1646	7	b2	140	1	7	1695.818	1994.658
1647	7	b2	139	1	7	1695.818	1994.658
1648	7	b2	132	1	11	2056.255	2399.401
1649	7	b2	131	1	11	2056.255	2399.401
1650	7	b2	130	1	11	2056.255	2399.401
1651	7	b2	144	1	7	2541.056	2838.712
1652	7	b2	143	1	7	2541.056	2838.712
1653	7	b2	142	1	7	2541.056	2838.712
1654	7	b2	141	1	11	3429.133	3769.067
1655	7	b2	140	1	11	3429.133	3769.067
1656	7	b2	139	1	11	3429.133	3769.067
1657	7	c2	129	1	8	1313.167	1377.872
1658	7	c2	128	1	8	1313.167	1377.872
1659	7	c2	127	1	8	1313.167	1377.872
1660	7	c2	132	1	8	1622.185	1687.289
1661	7	c2	131	1	8	1622.185	1687.289
1662	7	c2	130	1	8	1622.185	1687.289
1663	7	c2	129	1	10	1687.289	1754.186
1664	7	c2	128	1	10	1687.289	1754.186
1665	7	c2	127	1	10	1687.289	1754.186
1666	7	c2	138	1	8	1954.27	2018.558
1667	7	c2	137	1	8	1954.27	2018.558
1668	7	c2	136	1	8	1954.27	2018.558
1669	7	c2	141	1	8	2018.558	2082.614
1670	7	c2	140	1	8	2018.558	2082.614
1671	7	c2	139	1	8	2018.558	2082.614
1672	7	c2	135	1	10	2290.656	2356.226
1673	7	c2	134	1	10	2290.656	2356.226
1674	7	c2	133	1	10	2290.656	2356.226
1675	7	c2	144	1	8	2838.712	2903.086
1676	7	c2	143	1	8	2838.712	2903.086
1677	7	c2	142	1	8	2838.712	2903.086
1678	7	c2	138	1	10	3064.86	3129.312
1679	7	c2	137	1	10	3064.86	3129.312
1680	7	c2	136	1	10	3064.86	3129.312
1681	7	c2	141	1	10	3366.258	3429.133
1682	7	c2	140	1	10	3366.258	3429.133
1683	7	c2	139	1	10	3366.258	3429.133
1684	7	c2	144	1	10	3820.895	3885.727
1685	7	c2	143	1	10	3820.895	3885.727
1686	7	c2	142	1	10	3820.895	3885.727
1687	7	d2	135	1	8	1666.683	1731.388
1688	7	d2	134	1	8	1666.683	1731.388
1689	7	d2	133	1	8	1666.683	1731.388
1690	7	d2	132	1	10	1991.152	2056.255
1691	7	d2	131	1	10	1991.152	2056.255
1692	7	d2	130	1	10	1991.152	2056.255
1693	7	e2	127	1	9	1377.872	1478.376
1694	7	e2	128	1	9	1478.376	1583.351
1695	7	e2	129	1	9	1583.351	1684.81
1696	7	e2	130	1	9	1687.289	1787.852
1697	7	e2	131	1	9	1787.852	1889.113
1698	7	e2	132	1	9	1889.113	1991.152
1699	7	e2	133	1	9	1991.152	2090.259
1700	7	e2	134	1	9	2090.259	2190.816
1701	7	e2	135	1	9	2190.816	2290.656
1702	7	e2	127	1	12	2290.656	2343.337
1703	7	e2	128	1	12	2343.337	2396.567
1704	7	e2	129	1	12	2396.567	2448.955
1705	7	e2	130	1	12	2448.955	2501.501
1706	7	e2	131	1	12	2501.501	2554.434
1707	7	e2	132	1	12	2554.434	2607.876
1708	7	e2	136	1	9	2607.876	2704.564
1709	7	e2	133	1	12	2704.564	2757.645
1710	7	e2	134	1	12	2757.645	2810.398
1711	7	e2	135	1	12	2810.398	2862.415
1712	7	e2	137	1	9	2862.415	2962.9
1713	7	e2	138	1	9	2962.9	3064.86
1714	7	e2	139	1	9	3064.86	3165.756
1715	7	e2	140	1	9	3165.756	3268.085
1716	7	e2	141	1	9	3268.085	3366.258
1717	7	e2	142	1	9	3366.258	3465.157
1718	7	e2	143	1	9	3465.157	3563.654
1719	7	e2	136	1	12	3563.654	3616.43
1720	7	e2	137	1	12	3616.43	3669.013
1721	7	e2	138	1	12	3669.013	3722.113
1722	7	e2	144	1	9	3722.113	3820.895
1723	7	e2	139	1	12	3820.895	3873.097
1724	7	e2	140	1	12	3873.097	3926.055
1725	7	e2	141	1	12	3926.055	3977.903
1726	7	e2	142	1	12	4214.66	4267.988
1727	7	e2	143	1	12	4267.988	4320.561
1728	7	e2	144	1	12	4320.561	4373.358
1729	8	a1	145	3	1	0	301.507
1730	8	a1	146	2	1	0	301.507
1731	8	a1	147	1	1	0	301.507
1732	8	a1	148	1	5	630.928	954.823
1733	8	a1	147	1	5	630.928	954.823
1734	8	a1	145	3	5	630.928	954.823
1735	8	b1	150	2	1	24	325.507
1736	8	b1	149	2	1	24	325.507
1737	8	b1	148	1	1	24	325.507
1738	8	b1	150	2	5	630.928	954.823
1739	8	b1	149	2	5	630.928	954.823
1740	8	b1	146	2	5	630.928	954.823
1741	8	c1	145	3	2	301.507	366.212
1742	8	c1	146	2	2	301.507	366.212
1743	8	c1	147	1	2	301.507	366.212
1744	8	c1	146	2	4	466.715	531.819
1745	8	c1	147	1	4	466.715	531.819
1746	8	c1	145	3	4	466.715	531.819
1747	8	c1	150	2	4	564.031	630.928
1748	8	c1	149	2	4	564.031	630.928
1749	8	c1	148	1	4	564.031	630.928
1750	8	d1	150	2	2	325.507	390.212
1751	8	d1	149	2	2	325.507	390.212
1752	8	d1	148	1	2	325.507	390.212
1753	8	e1	147	1	3	366.212	466.715
1754	8	e1	148	1	3	466.715	559.732
1755	8	e1	145	3	6	954.823	1008.927
1756	8	e1	146	2	6	1008.927	1056.023
1757	8	f1	146	2	3	366.212	466.715
1758	8	f1	149	2	3	466.715	559.732
1759	8	f1	147	1	6	954.823	1008.927
1760	8	f1	149	2	6	1008.927	1056.023
1761	8	g1	145	3	3	366.212	466.715
1762	8	g1	150	2	3	466.715	564.031
1763	8	g1	148	1	6	954.823	1009.134
1764	8	g1	150	2	6	1009.134	1056.232
1765	8	a2	148	1	7	1009.134	1310.64
1766	8	a2	147	1	7	1009.134	1310.64
1767	8	a2	145	3	7	1009.134	1310.64
1768	8	a2	148	1	11	1731.313	2055.207
1769	8	a2	147	1	11	1731.313	2055.207
1770	8	a2	145	3	11	1731.313	2055.207
1771	8	b2	150	2	7	1056.232	1357.739
1772	8	b2	149	2	7	1056.232	1357.739
1773	8	b2	146	2	7	1056.232	1357.739
1774	8	b2	150	2	11	2014.826	2338.72
1775	8	b2	149	2	11	2014.826	2338.72
1776	8	b2	146	2	11	2014.826	2338.72
1777	8	c2	148	1	8	1310.64	1375.345
1778	8	c2	147	1	8	1310.64	1375.345
1779	8	c2	145	3	8	1310.64	1375.345
1780	8	c2	148	1	10	1666.209	1731.313
1781	8	c2	147	1	10	1666.209	1731.313
1782	8	c2	145	3	10	1666.209	1731.313
1783	8	c2	150	2	10	1947.929	2014.826
1784	8	c2	149	2	10	1947.929	2014.826
1785	8	c2	146	2	10	1947.929	2014.826
1786	8	d2	150	2	8	1357.739	1422.443
1787	8	d2	149	2	8	1357.739	1422.443
1788	8	d2	146	2	8	1357.739	1422.443
1789	8	e2	145	3	9	1375.345	1475.849
1790	8	e2	147	1	9	1475.849	1573.164
1791	8	e2	148	1	9	1573.164	1666.209
1792	8	e2	146	2	9	1666.209	1761.17
1793	8	e2	149	2	9	1761.17	1853.911
1794	8	e2	150	2	9	1853.911	1947.929
1795	8	e2	145	3	12	2055.207	2109.575
1796	8	e2	147	1	12	2109.575	2156.545
1797	8	e2	148	1	12	2156.545	2203.724
1798	8	e2	146	2	12	2338.72	2386.232
1799	8	e2	149	2	12	2386.232	2433.801
1800	8	e2	150	2	12	2433.801	2481.095
1801	9	a1	153	1	1	8	309.507
1802	9	a1	151	1	1	8	309.507
1803	9	a1	152	3	1	8	309.507
1804	9	a1	160	3	1	309.507	608.347
1805	9	a1	158	1	1	309.507	608.347
1806	9	a1	157	1	1	309.507	608.347
1807	9	a1	151	1	5	608.347	951.492
1808	9	a1	153	1	5	608.347	951.492
1809	9	a1	152	3	5	608.347	951.492
1810	9	a1	158	1	5	951.492	1282.944
1811	9	a1	160	3	5	951.492	1282.944
1812	9	a1	157	1	5	951.492	1282.944
1813	9	a1	165	1	5	1282.944	1622.878
1814	9	a1	164	3	5	1282.944	1622.878
1815	9	a1	163	1	5	1282.944	1622.878
1816	9	a1	172	3	1	1622.878	1925.375
1817	9	a1	170	1	1	1622.878	1925.375
1818	9	a1	169	1	1	1622.878	1925.375
1819	9	a1	177	1	1	1925.375	2234.401
1820	9	a1	175	1	1	1925.375	2234.401
1821	9	a1	176	3	1	1925.375	2234.401
1822	9	a1	172	3	5	2234.401	2582.159
1823	9	a1	169	1	5	2234.401	2582.159
1824	9	a1	170	1	5	2234.401	2582.159
1825	9	a1	177	1	5	2582.159	2920.03
1826	9	a1	175	1	5	2582.159	2920.03
1827	9	a1	176	3	5	2582.159	2920.03
1828	9	a1	184	3	1	2920.03	3216.973
1829	9	a1	182	1	1	2920.03	3216.973
1830	9	a1	181	1	1	2920.03	3216.973
1831	9	a1	180	3	5	3422.788	3754.535
1832	9	a1	178	1	5	3422.788	3754.535
1833	9	a1	179	1	5	3422.788	3754.535
1834	9	a1	185	1	5	3754.535	4093.998
1835	9	a1	186	1	5	3754.535	4093.998
1836	9	a1	183	1	5	3754.535	4093.998
1837	9	b1	155	1	1	24	325.507
1838	9	b1	156	3	1	24	325.507
1839	9	b1	154	1	1	24	325.507
1840	9	b1	162	1	1	325.507	624.347
1841	9	b1	161	1	1	325.507	624.347
1842	9	b1	159	1	1	325.507	624.347
1843	9	b1	165	1	1	624.347	924.818
1844	9	b1	163	1	1	624.347	924.818
1845	9	b1	164	3	1	624.347	924.818
1846	9	b1	156	3	5	924.818	1256.27
1847	9	b1	154	1	5	924.818	1256.27
1848	9	b1	155	1	5	924.818	1256.27
1849	9	b1	161	1	5	1256.27	1596.205
1850	9	b1	162	1	5	1256.27	1596.205
1851	9	b1	159	1	5	1256.27	1596.205
1852	9	b1	167	1	1	1596.205	1898.701
1853	9	b1	168	3	1	1596.205	1898.701
1854	9	b1	166	1	1	1596.205	1898.701
1855	9	b1	174	1	1	1898.701	2207.728
1856	9	b1	173	1	1	1898.701	2207.728
1857	9	b1	171	1	1	1898.701	2207.728
1858	9	b1	166	1	5	2207.728	2555.485
1859	9	b1	167	1	5	2207.728	2555.485
1860	9	b1	168	3	5	2207.728	2555.485
1861	9	b1	171	1	5	2555.485	2893.356
1862	9	b1	173	1	5	2555.485	2893.356
1863	9	b1	174	1	5	2555.485	2893.356
1864	9	b1	179	1	1	2893.356	3190.299
1865	9	b1	180	3	1	2893.356	3190.299
1866	9	b1	178	1	1	2893.356	3190.299
1867	9	b1	186	1	1	3190.299	3481.428
1868	9	b1	185	1	1	3190.299	3481.428
1869	9	b1	183	1	1	3190.299	3481.428
1870	9	b1	182	1	5	3510.3	3849.763
1871	9	b1	184	3	5	3510.3	3849.763
1872	9	b1	181	1	5	3510.3	3849.763
1873	9	c1	153	1	2	309.507	374.212
1874	9	c1	151	1	2	309.507	374.212
1875	9	c1	152	3	2	309.507	374.212
1876	9	c1	151	1	4	474.715	539.819
1877	9	c1	153	1	4	474.715	539.819
1878	9	c1	152	3	4	474.715	539.819
1879	9	c1	156	3	4	572.031	638.928
1880	9	c1	154	1	4	572.031	638.928
1881	9	c1	155	1	4	572.031	638.928
1882	9	c1	162	1	2	638.928	703.217
1883	9	c1	161	1	2	638.928	703.217
1884	9	c1	159	1	2	638.928	703.217
1885	9	c1	158	1	4	768.874	832.929
1886	9	c1	160	3	4	768.874	832.929
1887	9	c1	157	1	4	768.874	832.929
1888	9	c1	161	1	4	860.316	925.886
1889	9	c1	162	1	4	860.316	925.886
1890	9	c1	159	1	4	860.316	925.886
1891	9	c1	165	1	4	1106.038	1170.412
1892	9	c1	164	3	4	1106.038	1170.412
1893	9	c1	163	1	4	1106.038	1170.412
1894	9	c1	167	1	2	1898.701	1963.153
1895	9	c1	168	3	2	1898.701	1963.153
1896	9	c1	166	1	2	1898.701	1963.153
1897	9	c1	166	1	4	2068.224	2131.098
1898	9	c1	167	1	4	2068.224	2131.098
1899	9	c1	168	3	4	2068.224	2131.098
1900	9	c1	172	3	4	2162.273	2227.105
1901	9	c1	169	1	4	2162.273	2227.105
1902	9	c1	170	1	4	2162.273	2227.105
1903	9	c1	177	1	2	2234.401	2299.091
1904	9	c1	175	1	2	2234.401	2299.091
1905	9	c1	176	3	2	2234.401	2299.091
1906	9	c1	171	1	4	2366.85	2432.015
1907	9	c1	173	1	4	2366.85	2432.015
1908	9	c1	174	1	4	2366.85	2432.015
1909	9	c1	177	1	4	2454.708	2519.459
1910	9	c1	175	1	4	2454.708	2519.459
1911	9	c1	176	3	4	2454.708	2519.459
1912	9	c1	179	1	2	3190.299	3255.085
1913	9	c1	180	3	2	3190.299	3255.085
1914	9	c1	178	1	2	3190.299	3255.085
1915	9	c1	180	3	4	3356.254	3422.788
1916	9	c1	178	1	4	3356.254	3422.788
1917	9	c1	179	1	4	3356.254	3422.788
1918	9	c1	182	1	4	3445.464	3510.3
1919	9	c1	184	3	4	3445.464	3510.3
1920	9	c1	181	1	4	3445.464	3510.3
1921	9	c1	185	1	4	3642.381	3706.148
1922	9	c1	186	1	4	3642.381	3706.148
1923	9	c1	183	1	4	3642.381	3706.148
1924	9	d1	155	1	2	325.507	390.212
1925	9	d1	156	3	2	325.507	390.212
1926	9	d1	154	1	2	325.507	390.212
1927	9	d1	160	3	2	608.347	673.45
1928	9	d1	158	1	2	608.347	673.45
1929	9	d1	157	1	2	608.347	673.45
1930	9	d1	165	1	2	924.818	991.716
1931	9	d1	163	1	2	924.818	991.716
1932	9	d1	164	3	2	924.818	991.716
1933	9	d1	172	3	2	1925.375	1989.664
1934	9	d1	170	1	2	1925.375	1989.664
1935	9	d1	169	1	2	1925.375	1989.664
1936	9	d1	174	1	2	2207.728	2271.783
1937	9	d1	173	1	2	2207.728	2271.783
1938	9	d1	171	1	2	2207.728	2271.783
1939	9	d1	184	3	2	3216.973	3282.543
1940	9	d1	182	1	2	3216.973	3282.543
1941	9	d1	181	1	2	3216.973	3282.543
1942	9	d1	186	1	2	3481.428	3545.802
1943	9	d1	185	1	2	3481.428	3545.802
1944	9	d1	183	1	2	3481.428	3545.802
1945	9	e1	152	3	3	374.212	474.715
1946	9	e1	154	1	3	474.715	572.031
1947	9	e1	157	1	3	673.45	762.417
1948	9	e1	159	1	3	762.417	849.457
1949	9	e1	152	3	6	951.492	1005.873
1950	9	e1	165	1	3	1005.873	1106.038
1951	9	e1	155	1	6	1256.27	1308.369
1952	9	e1	157	1	6	1308.369	1349.646
1953	9	e1	159	1	6	1596.205	1638.38
1954	9	e1	164	3	6	1638.38	1685.736
1955	9	e1	166	1	3	1963.153	2068.224
1956	9	e1	172	3	3	2068.224	2162.273
1957	9	e1	171	1	3	2271.783	2366.85
1958	9	e1	177	1	3	2366.85	2454.708
1959	9	e1	168	3	6	2555.485	2611.105
1960	9	e1	169	1	6	2611.105	2658.94
1961	9	e1	174	1	6	2893.356	2935.716
1962	9	e1	176	3	6	2935.716	2982.594
1963	9	e1	178	1	3	3255.085	3354.235
1964	9	e1	182	1	3	3354.235	3445.464
1965	9	e1	183	1	3	3545.802	3637.082
1966	9	e1	179	1	6	3754.535	3806.925
1967	9	e1	181	1	6	3849.763	3892.354
1968	9	e1	183	1	6	4093.998	4136.073
1969	9	f1	151	1	3	374.212	474.715
1970	9	f1	156	3	3	474.715	572.031
1971	9	f1	158	1	3	673.45	768.874
1972	9	f1	162	1	3	768.874	856.521
1973	9	f1	153	1	6	951.492	1003.928
1974	9	f1	164	3	3	1003.928	1102.985
1975	9	f1	154	1	6	1256.27	1310.75
1976	9	f1	160	3	6	1310.75	1358.042
1977	9	f1	162	1	6	1596.205	1643.56
1978	9	f1	165	1	6	1643.56	1685.84
1979	9	f1	168	3	3	1963.153	2065.192
1980	9	f1	169	1	3	2065.192	2157.937
1981	9	f1	173	1	3	2271.783	2362.615
1982	9	f1	175	1	3	2362.615	2453.357
1983	9	f1	167	1	6	2555.485	2607.762
1984	9	f1	170	1	6	2607.762	2650.281
1985	9	f1	173	1	6	2893.356	2935.716
1986	9	f1	175	1	6	2935.716	2977.763
1987	9	f1	180	3	3	3255.085	3356.254
1988	9	f1	184	3	3	3356.254	3444.927
1989	9	f1	185	1	3	3545.802	3642.381
1990	9	f1	178	1	6	3754.535	3806.925
1991	9	f1	184	3	6	3849.763	3897.467
1992	9	f1	186	1	6	4093.998	4141.674
1993	9	g1	153	1	3	374.212	474.715
1994	9	g1	155	1	3	474.715	567.732
1995	9	g1	160	3	3	673.45	767.59
1996	9	g1	161	1	3	767.59	860.316
1997	9	g1	151	1	6	951.492	1003.928
1998	9	g1	163	1	3	1003.928	1100.944
1999	9	g1	156	3	6	1256.27	1310.75
2000	9	g1	158	1	6	1310.75	1358.042
2001	9	g1	161	1	6	1596.205	1638.168
2002	9	g1	163	1	6	1638.168	1679.783
2003	9	g1	167	1	3	1963.153	2065.785
2004	9	g1	170	1	3	2065.785	2154.588
2005	9	g1	174	1	3	2271.783	2359.046
2006	9	g1	176	3	3	2359.046	2452.298
2007	9	g1	166	1	6	2555.485	2611.105
2008	9	g1	172	3	6	2611.105	2658.94
2009	9	g1	171	1	6	2893.356	2940.661
2010	9	g1	177	1	6	2940.661	2982.477
2011	9	g1	179	1	3	3255.085	3352.117
2012	9	g1	181	1	3	3352.117	3443.346
2013	9	g1	186	1	3	3545.802	3637.082
2014	9	g1	180	3	6	3754.535	3808.979
2015	9	g1	182	1	6	3849.763	3897.467
2016	9	g1	185	1	6	4093.998	4135.875
2017	9	a2	152	3	7	1005.873	1307.38
2018	9	a2	153	1	7	1005.873	1307.38
2019	9	a2	151	1	7	1005.873	1307.38
2020	9	a2	154	1	7	1310.75	1609.59
2021	9	a2	156	3	7	1310.75	1609.59
2022	9	a2	155	1	7	1310.75	1609.59
2023	9	a2	162	1	7	1643.56	1944.032
2024	9	a2	159	1	7	1643.56	1944.032
2025	9	a2	161	1	7	1643.56	1944.032
2026	9	a2	152	3	11	1944.032	2275.483
2027	9	a2	153	1	11	1944.032	2275.483
2028	9	a2	151	1	11	1944.032	2275.483
2029	9	a2	160	3	11	2306.43	2646.364
2030	9	a2	158	1	11	2306.43	2646.364
2031	9	a2	157	1	11	2306.43	2646.364
2032	9	a2	172	3	7	2658.94	2961.436
2033	9	a2	169	1	7	2658.94	2961.436
2034	9	a2	170	1	7	2658.94	2961.436
2035	9	a2	176	3	7	2982.594	3291.621
2036	9	a2	177	1	7	2982.594	3291.621
2037	9	a2	175	1	7	2982.594	3291.621
2038	9	a2	165	1	11	3338.16	3685.918
2039	9	a2	164	3	11	3338.16	3685.918
2040	9	a2	163	1	11	3338.16	3685.918
2041	9	a2	180	3	7	3808.979	4103.597
2042	9	a2	178	1	7	3808.979	4103.597
2043	9	a2	179	1	7	3808.979	4103.597
2044	9	a2	186	1	7	4141.674	4438.617
2045	9	a2	183	1	7	4141.674	4438.617
2046	9	a2	185	1	7	4141.674	4438.617
2047	9	a2	171	1	11	4633.159	4964.907
2048	9	a2	173	1	11	4633.159	4964.907
2049	9	a2	174	1	11	4633.159	4964.907
2050	9	a2	176	3	11	5072.661	5412.124
2051	9	a2	177	1	11	5072.661	5412.124
2052	9	a2	175	1	11	5072.661	5412.124
2053	9	a2	180	3	11	5529.162	5860.249
2054	9	a2	178	1	11	5529.162	5860.249
2055	9	a2	179	1	11	5529.162	5860.249
2056	9	a2	184	3	11	5985.431	6319.175
2057	9	a2	182	1	11	5985.431	6319.175
2058	9	a2	181	1	11	5985.431	6319.175
2059	9	a2	186	1	11	6448.715	6781.71
2060	9	a2	183	1	11	6448.715	6781.71
2061	9	a2	185	1	11	6448.715	6781.71
2062	9	b2	160	3	7	1358.042	1659.549
2063	9	b2	158	1	7	1358.042	1659.549
2064	9	b2	157	1	7	1358.042	1659.549
2065	9	b2	165	1	7	1685.84	1984.68
2066	9	b2	164	3	7	1685.84	1984.68
2067	9	b2	163	1	7	1685.84	1984.68
2068	9	b2	154	1	11	2019.938	2363.083
2069	9	b2	156	3	11	2019.938	2363.083
2070	9	b2	155	1	11	2019.938	2363.083
2071	9	b2	166	1	7	2611.105	2908.761
2072	9	b2	168	3	7	2611.105	2908.761
2073	9	b2	167	1	7	2611.105	2908.761
2074	9	b2	171	1	7	2940.661	3250.528
2075	9	b2	173	1	7	2940.661	3250.528
2076	9	b2	174	1	7	2940.661	3250.528
2077	9	b2	162	1	11	3250.528	3596.732
2078	9	b2	159	1	11	3250.528	3596.732
2079	9	b2	161	1	11	3250.528	3596.732
2080	9	b2	166	1	11	3621.064	3949.996
2081	9	b2	168	3	11	3621.064	3949.996
2082	9	b2	167	1	11	3621.064	3949.996
2083	9	b2	184	3	7	3949.996	4251.898
2084	9	b2	182	1	7	3949.996	4251.898
2085	9	b2	181	1	7	3949.996	4251.898
2086	9	b2	172	3	11	4349.65	4687.52
2087	9	b2	169	1	11	4349.65	4687.52
2088	9	b2	170	1	11	4349.65	4687.52
2089	9	c2	152	3	8	1307.38	1372.084
2090	9	c2	153	1	8	1307.38	1372.084
2091	9	c2	151	1	8	1307.38	1372.084
2092	9	c2	154	1	8	1609.59	1674.694
2093	9	c2	156	3	8	1609.59	1674.694
2094	9	c2	155	1	8	1609.59	1674.694
2095	9	c2	152	3	10	1674.694	1741.591
2096	9	c2	153	1	10	1674.694	1741.591
2097	9	c2	151	1	10	1674.694	1741.591
2098	9	c2	162	1	8	1944.032	2008.32
2099	9	c2	159	1	8	1944.032	2008.32
2100	9	c2	161	1	8	1944.032	2008.32
2101	9	c2	165	1	8	2008.32	2072.376
2102	9	c2	164	3	8	2008.32	2072.376
2103	9	c2	163	1	8	2008.32	2072.376
2104	9	c2	160	3	10	2240.859	2306.43
2105	9	c2	158	1	10	2240.859	2306.43
2106	9	c2	157	1	10	2240.859	2306.43
2107	9	c2	166	1	8	2908.761	2973.135
2108	9	c2	168	3	8	2908.761	2973.135
2109	9	c2	167	1	8	2908.761	2973.135
2110	9	c2	162	1	10	2982.982	3047.434
2111	9	c2	159	1	10	2982.982	3047.434
2112	9	c2	161	1	10	2982.982	3047.434
2113	9	c2	171	1	8	3250.528	3313.402
2114	9	c2	173	1	8	3250.528	3313.402
2115	9	c2	174	1	8	3250.528	3313.402
2116	9	c2	176	3	8	3313.402	3378.234
2117	9	c2	177	1	8	3313.402	3378.234
2118	9	c2	175	1	8	3313.402	3378.234
2119	9	c2	166	1	10	3556.374	3621.064
2120	9	c2	168	3	10	3556.374	3621.064
2121	9	c2	167	1	10	3556.374	3621.064
2122	9	c2	180	3	8	4103.597	4168.761
2123	9	c2	178	1	8	4103.597	4168.761
2124	9	c2	179	1	8	4103.597	4168.761
2125	9	c2	184	3	8	4251.898	4316.649
2126	9	c2	182	1	8	4251.898	4316.649
2127	9	c2	181	1	8	4251.898	4316.649
2128	9	c2	186	1	8	4438.617	4503.403
2129	9	c2	183	1	8	4438.617	4503.403
2130	9	c2	185	1	8	4438.617	4503.403
2131	9	c2	171	1	10	4566.625	4633.159
2132	9	c2	173	1	10	4566.625	4633.159
2133	9	c2	174	1	10	4566.625	4633.159
2134	9	c2	176	3	10	5007.825	5072.661
2135	9	c2	177	1	10	5007.825	5072.661
2136	9	c2	175	1	10	5007.825	5072.661
2137	9	c2	180	3	10	5465.396	5529.162
2138	9	c2	178	1	10	5465.396	5529.162
2139	9	c2	179	1	10	5465.396	5529.162
2140	9	c2	184	3	10	5919.093	5985.431
2141	9	c2	182	1	10	5919.093	5985.431
2142	9	c2	181	1	10	5919.093	5985.431
2143	9	c2	186	1	10	6383.465	6448.715
2144	9	c2	183	1	10	6383.465	6448.715
2145	9	c2	185	1	10	6383.465	6448.715
2146	9	d2	160	3	8	1659.549	1724.254
2147	9	d2	158	1	8	1659.549	1724.254
2148	9	d2	157	1	8	1659.549	1724.254
2149	9	d2	154	1	10	1954.834	2019.938
2150	9	d2	156	3	10	1954.834	2019.938
2151	9	d2	155	1	10	1954.834	2019.938
2152	9	d2	172	3	8	2961.436	3028.333
2153	9	d2	169	1	8	2961.436	3028.333
2154	9	d2	170	1	8	2961.436	3028.333
2155	9	d2	165	1	10	3273.872	3338.16
2156	9	d2	164	3	10	3273.872	3338.16
2157	9	d2	163	1	10	3273.872	3338.16
2158	9	d2	172	3	10	4285.594	4349.65
2159	9	d2	169	1	10	4285.594	4349.65
2160	9	d2	170	1	10	4285.594	4349.65
2161	9	e2	151	1	9	1372.084	1472.588
2162	9	e2	153	1	9	1472.588	1577.564
2163	9	e2	152	3	9	1577.564	1670.285
2164	9	e2	155	1	9	1674.694	1769.655
2165	9	e2	156	3	9	1769.655	1863.94
2166	9	e2	154	1	9	1863.94	1954.834
2167	9	e2	157	1	9	1954.834	2048.082
2168	9	e2	158	1	9	2048.082	2144.152
2169	9	e2	160	3	9	2144.152	2240.859
2170	9	e2	161	1	9	2240.859	2335.872
2171	9	e2	151	1	12	2335.872	2388.325
2172	9	e2	153	1	12	2388.325	2440.319
2173	9	e2	152	3	12	2440.319	2487.65
2174	9	e2	155	1	12	2487.65	2535.582
2175	9	e2	156	3	12	2535.582	2583.417
2176	9	e2	154	1	12	2583.417	2630.722
2177	9	e2	159	1	9	2630.722	2730.317
2178	9	e2	157	1	12	2730.317	2782.805
2179	9	e2	158	1	12	2782.805	2835.39
2180	9	e2	160	3	12	2835.39	2882.51
2181	9	e2	162	1	9	2882.51	2982.982
2182	9	e2	163	1	9	2982.982	3085.533
2183	9	e2	164	3	9	3085.533	3180.737
2184	9	e2	165	1	9	3180.737	3273.872
2185	9	e2	167	1	9	3273.872	3370.207
2186	9	e2	168	3	9	3370.207	3464.233
2187	9	e2	166	1	9	3464.233	3556.374
2188	9	e2	170	1	9	3556.374	3648.584
2189	9	e2	161	1	12	3648.584	3701.187
2190	9	e2	159	1	12	3701.187	3753.3
2191	9	e2	162	1	12	3753.3	3806.6
2192	9	e2	163	1	12	3806.6	3860.25
2193	9	e2	164	3	12	3860.25	3907.334
2194	9	e2	165	1	12	3907.334	3954.713
2195	9	e2	167	1	12	3954.713	4002.546
2196	9	e2	168	3	12	4002.546	4049.186
2197	9	e2	166	1	12	4049.186	4095.946
2198	9	e2	169	1	9	4095.946	4192.883
2199	9	e2	172	3	9	4192.883	4285.594
2200	9	e2	174	1	9	4285.594	4377.78
2201	9	e2	173	1	9	4377.78	4474.522
2202	9	e2	171	1	9	4474.522	4566.625
2203	9	e2	175	1	9	4566.625	4660.401
2204	9	e2	177	1	9	4660.401	4755.857
2205	9	e2	170	1	12	4755.857	4807.307
2206	9	e2	169	1	12	4807.307	4858.759
2207	9	e2	172	3	12	4858.759	4906.17
2208	9	e2	176	3	9	4906.17	5007.825
2209	9	e2	174	1	12	5007.825	5063.1
2210	9	e2	173	1	12	5063.1	5118.351
2211	9	e2	171	1	12	5118.351	5173.23
2212	9	e2	179	1	9	5173.23	5270.017
2213	9	e2	178	1	9	5270.017	5372.306
2214	9	e2	180	3	9	5372.306	5465.396
2215	9	e2	175	1	12	5465.396	5520.121
2216	9	e2	177	1	12	5520.121	5574.633
2217	9	e2	176	3	12	5574.633	5621.837
2218	9	e2	181	1	9	5621.837	5724.504
2219	9	e2	182	1	9	5724.504	5826.36
2220	9	e2	184	3	9	5826.36	5919.093
2221	9	e2	179	1	12	5919.093	5972.881
2222	9	e2	178	1	12	5972.881	6027.401
2223	9	e2	180	3	12	6027.401	6074.476
2224	9	e2	185	1	9	6074.476	6175.584
2225	9	e2	183	1	9	6175.584	6279.987
2226	9	e2	186	1	9	6279.987	6383.465
2227	9	e2	181	1	12	6383.465	6437.164
2228	9	e2	182	1	12	6437.164	6490.126
2229	9	e2	184	3	12	6490.126	6537.977
2230	9	e2	185	1	12	6781.71	6829.01
2231	9	e2	183	1	12	6829.01	6876.822
2232	9	e2	186	1	12	6876.822	6924.349
2233	10	a1	187	2	1	0	301.507
2234	10	a1	188	3	1	0	301.507
2235	10	a1	189	1	1	0	301.507
2236	10	a1	191	2	5	630.928	954.823
2237	10	a1	188	3	5	630.928	954.823
2238	10	a1	187	2	5	630.928	954.823
2239	10	b1	192	1	1	16	317.507
2240	10	b1	191	2	1	16	317.507
2241	10	b1	190	1	1	16	317.507
2242	10	b1	192	1	5	630.928	954.823
2243	10	b1	190	1	5	630.928	954.823
2244	10	b1	189	1	5	630.928	954.823
2245	10	c1	187	2	2	301.507	366.212
2246	10	c1	188	3	2	301.507	366.212
2247	10	c1	189	1	2	301.507	366.212
2248	10	c1	189	1	4	466.715	531.819
2249	10	c1	188	3	4	466.715	531.819
2250	10	c1	187	2	4	466.715	531.819
2251	10	c1	191	2	4	564.031	630.928
2252	10	c1	192	1	4	564.031	630.928
2253	10	c1	190	1	4	564.031	630.928
2254	10	d1	192	1	2	317.507	382.212
2255	10	d1	191	2	2	317.507	382.212
2256	10	d1	190	1	2	317.507	382.212
2257	10	e1	189	1	3	366.212	466.715
2258	10	e1	190	1	3	466.715	559.732
2259	10	e1	187	2	6	954.823	1008.927
2260	10	e1	189	1	6	1008.927	1056.023
2261	10	f1	188	3	3	366.212	466.715
2262	10	f1	191	2	3	466.715	564.031
2263	10	f1	188	3	6	954.823	1009.134
2264	10	f1	190	1	6	1009.134	1056.232
2265	10	g1	187	2	3	366.212	466.715
2266	10	g1	192	1	3	466.715	564.031
2267	10	g1	191	2	6	954.823	1009.134
2268	10	g1	192	1	6	1009.134	1056.232
2269	10	a2	188	3	7	1009.134	1310.64
2270	10	a2	191	2	7	1009.134	1310.64
2271	10	a2	187	2	7	1009.134	1310.64
2272	10	a2	188	3	11	1738.65	2062.544
2273	10	a2	191	2	11	1738.65	2062.544
2274	10	a2	187	2	11	1738.65	2062.544
2275	10	b2	190	1	7	1056.232	1357.739
2276	10	b2	192	1	7	1056.232	1357.739
2277	10	b2	189	1	7	1056.232	1357.739
2278	10	b2	190	1	11	2022.163	2346.058
2279	10	b2	192	1	11	2022.163	2346.058
2280	10	b2	189	1	11	2022.163	2346.058
2281	10	c2	188	3	8	1310.64	1375.345
2282	10	c2	191	2	8	1310.64	1375.345
2283	10	c2	187	2	8	1310.64	1375.345
2284	10	c2	188	3	10	1673.546	1738.65
2285	10	c2	191	2	10	1673.546	1738.65
2286	10	c2	187	2	10	1673.546	1738.65
2287	10	c2	190	1	10	1955.266	2022.163
2288	10	c2	192	1	10	1955.266	2022.163
2289	10	c2	189	1	10	1955.266	2022.163
2290	10	d2	190	1	8	1357.739	1422.443
2291	10	d2	192	1	8	1357.739	1422.443
2292	10	d2	189	1	8	1357.739	1422.443
2293	10	e2	187	2	9	1375.345	1475.849
2294	10	e2	191	2	9	1475.849	1580.824
2295	10	e2	188	3	9	1580.824	1673.546
2296	10	e2	189	1	9	1673.546	1768.508
2297	10	e2	192	1	9	1768.508	1861.248
2298	10	e2	190	1	9	1861.248	1955.266
2299	10	e2	187	2	12	2062.544	2116.912
2300	10	e2	191	2	12	2116.912	2170.719
2301	10	e2	188	3	12	2170.719	2218.01
2302	10	e2	189	1	12	2346.058	2393.569
2303	10	e2	192	1	12	2393.569	2441.138
2304	10	e2	190	1	12	2441.138	2488.432
2305	11	a1	195	1	1	8	309.507
2306	11	a1	193	1	1	8	309.507
2307	11	a1	194	2	1	8	309.507
2308	11	a1	197	1	5	638.928	962.823
2309	11	a1	193	1	5	638.928	962.823
2310	11	a1	195	1	5	638.928	962.823
2311	11	b1	198	2	1	24	325.507
2312	11	b1	197	1	1	24	325.507
2313	11	b1	196	2	1	24	325.507
2314	11	b1	198	2	5	638.928	962.823
2315	11	b1	196	2	5	638.928	962.823
2316	11	b1	194	2	5	638.928	962.823
2317	11	c1	195	1	2	309.507	374.212
2318	11	c1	193	1	2	309.507	374.212
2319	11	c1	194	2	2	309.507	374.212
2320	11	c1	193	1	4	474.715	539.819
2321	11	c1	194	2	4	474.715	539.819
2322	11	c1	195	1	4	474.715	539.819
2323	11	c1	198	2	4	572.031	638.928
2324	11	c1	197	1	4	572.031	638.928
2325	11	c1	196	2	4	572.031	638.928
2326	11	d1	198	2	2	325.507	390.212
2327	11	d1	197	1	2	325.507	390.212
2328	11	d1	196	2	2	325.507	390.212
2329	11	e1	194	2	3	374.212	474.715
2330	11	e1	196	2	3	474.715	567.732
2331	11	e1	195	1	6	962.823	1016.927
2332	11	e1	196	2	6	1016.927	1064.023
2333	11	f1	193	1	3	374.212	474.715
2334	11	f1	197	1	3	474.715	567.732
2335	11	f1	193	1	6	962.823	1014.857
2336	11	f1	194	2	6	1014.857	1061.954
2337	11	g1	195	1	3	374.212	474.715
2338	11	g1	198	2	3	474.715	572.031
2339	11	g1	197	1	6	962.823	1017.134
2340	11	g1	198	2	6	1017.134	1064.232
2341	11	a2	197	1	7	1017.134	1318.64
2342	11	a2	195	1	7	1017.134	1318.64
2343	11	a2	193	1	7	1017.134	1318.64
2344	11	a2	197	1	11	1755.386	2079.281
2345	11	a2	195	1	11	1755.386	2079.281
2346	11	a2	193	1	11	1755.386	2079.281
2347	11	b2	198	2	7	1064.232	1365.739
2348	11	b2	196	2	7	1064.232	1365.739
2349	11	b2	194	2	7	1064.232	1365.739
2350	11	b2	198	2	11	2037.813	2361.708
2351	11	b2	196	2	11	2037.813	2361.708
2352	11	b2	194	2	11	2037.813	2361.708
2353	11	c2	197	1	8	1318.64	1383.345
2354	11	c2	195	1	8	1318.64	1383.345
2355	11	c2	193	1	8	1318.64	1383.345
2356	11	c2	197	1	10	1690.283	1755.386
2357	11	c2	195	1	10	1690.283	1755.386
2358	11	c2	193	1	10	1690.283	1755.386
2359	11	c2	198	2	10	1970.916	2037.813
2360	11	c2	196	2	10	1970.916	2037.813
2361	11	c2	194	2	10	1970.916	2037.813
2362	11	d2	198	2	8	1365.739	1430.443
2363	11	d2	196	2	8	1365.739	1430.443
2364	11	d2	194	2	8	1365.739	1430.443
2365	11	e2	193	1	9	1383.345	1483.849
2366	11	e2	195	1	9	1483.849	1588.824
2367	11	e2	197	1	9	1588.824	1690.283
2368	11	e2	194	2	9	1690.283	1783.008
2369	11	e2	196	2	9	1783.008	1878.325
2370	11	e2	198	2	9	1878.325	1970.916
2371	11	e2	193	1	12	2079.281	2133.412
2372	11	e2	195	1	12	2133.412	2187.378
2373	11	e2	197	1	12	2187.378	2241.591
2374	11	e2	194	2	12	2361.708	2408.426
2375	11	e2	196	2	12	2408.426	2456.576
2376	11	e2	198	2	12	2456.576	2504.096
2377	12	a1	201	1	1	16	317.507
2378	12	a1	200	1	1	16	317.507
2379	12	a1	199	1	1	16	317.507
2380	12	a1	207	1	1	317.507	616.347
2381	12	a1	206	1	1	317.507	616.347
2382	12	a1	205	1	1	317.507	616.347
2383	12	a1	200	1	5	616.347	959.492
2384	12	a1	199	1	5	616.347	959.492
2385	12	a1	201	1	5	616.347	959.492
2386	12	a1	206	1	5	959.492	1290.944
2387	12	a1	205	1	5	959.492	1290.944
2388	12	a1	207	1	5	959.492	1290.944
2389	12	a1	212	1	5	1290.944	1630.878
2390	12	a1	211	1	5	1290.944	1630.878
2391	12	a1	213	1	5	1290.944	1630.878
2392	12	a1	219	1	1	1630.878	1933.375
2393	12	a1	218	1	1	1630.878	1933.375
2394	12	a1	217	1	1	1630.878	1933.375
2395	12	a1	225	1	1	1933.375	2242.401
2396	12	a1	224	1	1	1933.375	2242.401
2397	12	a1	223	1	1	1933.375	2242.401
2398	12	a1	218	1	5	2242.401	2590.159
2399	12	a1	217	1	5	2242.401	2590.159
2400	12	a1	219	1	5	2242.401	2590.159
2401	12	a1	224	1	5	2590.159	2928.03
2402	12	a1	223	1	5	2590.159	2928.03
2403	12	a1	225	1	5	2590.159	2928.03
2404	12	a1	231	1	1	2928.03	3224.973
2405	12	a1	230	1	1	2928.03	3224.973
2406	12	a1	229	1	1	2928.03	3224.973
2407	12	a1	227	1	5	3440.195	3771.942
2408	12	a1	226	1	5	3440.195	3771.942
2409	12	a1	228	1	5	3440.195	3771.942
2410	12	a1	233	1	5	3771.942	4111.405
2411	12	a1	232	1	5	3771.942	4111.405
2412	12	a1	234	1	5	3771.942	4111.405
2413	12	b1	204	1	1	40	341.507
2414	12	b1	203	1	1	40	341.507
2415	12	b1	202	1	1	40	341.507
2416	12	b1	210	1	1	341.507	640.347
2417	12	b1	209	1	1	341.507	640.347
2418	12	b1	208	1	1	341.507	640.347
2419	12	b1	213	1	1	640.347	940.818
2420	12	b1	212	1	1	640.347	940.818
2421	12	b1	211	1	1	640.347	940.818
2422	12	b1	203	1	5	940.818	1272.27
2423	12	b1	202	1	5	940.818	1272.27
2424	12	b1	204	1	5	940.818	1272.27
2425	12	b1	209	1	5	1272.27	1612.205
2426	12	b1	208	1	5	1272.27	1612.205
2427	12	b1	210	1	5	1272.27	1612.205
2428	12	b1	216	1	1	1612.205	1914.701
2429	12	b1	215	1	1	1612.205	1914.701
2430	12	b1	214	1	1	1612.205	1914.701
2431	12	b1	222	1	1	1914.701	2223.728
2432	12	b1	221	1	1	1914.701	2223.728
2433	12	b1	220	1	1	1914.701	2223.728
2434	12	b1	215	1	5	2223.728	2571.485
2435	12	b1	214	1	5	2223.728	2571.485
2436	12	b1	216	1	5	2223.728	2571.485
2437	12	b1	221	1	5	2571.485	2909.356
2438	12	b1	220	1	5	2571.485	2909.356
2439	12	b1	222	1	5	2571.485	2909.356
2440	12	b1	228	1	1	2909.356	3206.299
2441	12	b1	227	1	1	2909.356	3206.299
2442	12	b1	226	1	1	2909.356	3206.299
2443	12	b1	234	1	1	3206.299	3497.428
2444	12	b1	233	1	1	3206.299	3497.428
2445	12	b1	232	1	1	3206.299	3497.428
2446	12	b1	230	1	5	3526.729	3866.191
2447	12	b1	229	1	5	3526.729	3866.191
2448	12	b1	231	1	5	3526.729	3866.191
2449	12	c1	201	1	2	317.507	382.212
2450	12	c1	200	1	2	317.507	382.212
2451	12	c1	199	1	2	317.507	382.212
2452	12	c1	200	1	4	482.715	547.819
2453	12	c1	199	1	4	482.715	547.819
2454	12	c1	201	1	4	482.715	547.819
2455	12	c1	203	1	4	575.732	642.63
2456	12	c1	202	1	4	575.732	642.63
2457	12	c1	204	1	4	575.732	642.63
2458	12	c1	210	1	2	642.63	706.918
2459	12	c1	209	1	2	642.63	706.918
2460	12	c1	208	1	2	642.63	706.918
2461	12	c1	206	1	4	769.559	833.615
2462	12	c1	205	1	4	769.559	833.615
2463	12	c1	207	1	4	769.559	833.615
2464	12	c1	209	1	4	859.73	925.3
2465	12	c1	208	1	4	859.73	925.3
2466	12	c1	210	1	4	859.73	925.3
2467	12	c1	213	1	2	940.818	1005.192
2468	12	c1	212	1	2	940.818	1005.192
2469	12	c1	211	1	2	940.818	1005.192
2470	12	c1	212	1	4	1111.061	1175.514
2471	12	c1	211	1	4	1111.061	1175.514
2472	12	c1	213	1	4	1111.061	1175.514
2473	12	c1	216	1	2	1914.701	1977.575
2474	12	c1	215	1	2	1914.701	1977.575
2475	12	c1	214	1	2	1914.701	1977.575
2476	12	c1	215	1	4	2076.482	2141.314
2477	12	c1	214	1	4	2076.482	2141.314
2478	12	c1	216	1	4	2076.482	2141.314
2479	12	c1	218	1	4	2169.021	2233.711
2480	12	c1	217	1	4	2169.021	2233.711
2481	12	c1	219	1	4	2169.021	2233.711
2482	12	c1	225	1	2	2242.401	2307.566
2483	12	c1	224	1	2	2242.401	2307.566
2484	12	c1	223	1	2	2242.401	2307.566
2485	12	c1	221	1	4	2376.964	2441.715
2486	12	c1	220	1	4	2376.964	2441.715
2487	12	c1	222	1	4	2376.964	2441.715
2488	12	c1	224	1	4	2468.356	2533.143
2489	12	c1	223	1	4	2468.356	2533.143
2490	12	c1	225	1	4	2468.356	2533.143
2491	12	c1	228	1	2	3206.299	3272.833
2492	12	c1	227	1	2	3206.299	3272.833
2493	12	c1	226	1	2	3206.299	3272.833
2494	12	c1	227	1	4	3375.359	3440.195
2495	12	c1	226	1	4	3375.359	3440.195
2496	12	c1	228	1	4	3375.359	3440.195
2497	12	c1	230	1	4	3462.962	3526.729
2498	12	c1	229	1	4	3462.962	3526.729
2499	12	c1	231	1	4	3462.962	3526.729
2500	12	c1	233	1	4	3652.112	3718.451
2501	12	c1	232	1	4	3652.112	3718.451
2502	12	c1	234	1	4	3652.112	3718.451
2503	12	d1	204	1	2	341.507	406.212
2504	12	d1	203	1	2	341.507	406.212
2505	12	d1	202	1	2	341.507	406.212
2506	12	d1	207	1	2	616.347	681.45
2507	12	d1	206	1	2	616.347	681.45
2508	12	d1	205	1	2	616.347	681.45
2509	12	d1	219	1	2	1933.375	2000.272
2510	12	d1	218	1	2	1933.375	2000.272
2511	12	d1	217	1	2	1933.375	2000.272
2512	12	d1	222	1	2	2223.728	2288.016
2513	12	d1	221	1	2	2223.728	2288.016
2514	12	d1	220	1	2	2223.728	2288.016
2515	12	d1	231	1	2	3224.973	3289.028
2516	12	d1	230	1	2	3224.973	3289.028
2517	12	d1	229	1	2	3224.973	3289.028
2518	12	d1	234	1	2	3497.428	3562.998
2519	12	d1	233	1	2	3497.428	3562.998
2520	12	d1	232	1	2	3497.428	3562.998
2521	12	e1	199	1	3	382.212	482.715
2522	12	e1	202	1	3	482.715	575.732
2523	12	e1	205	1	3	681.45	769.559
2524	12	e1	208	1	3	769.559	859.73
2525	12	e1	201	1	6	959.492	1011.66
2526	12	e1	211	1	3	1011.66	1111.061
2527	12	e1	204	1	6	1272.27	1323.345
2528	12	e1	207	1	6	1323.345	1365.176
2529	12	e1	210	1	6	1612.205	1653.798
2530	12	e1	213	1	6	1653.798	1695.818
2531	12	e1	214	1	3	1977.575	2076.482
2532	12	e1	217	1	3	2076.482	2169.021
2533	12	e1	220	1	3	2288.016	2376.964
2534	12	e1	223	1	3	2376.964	2468.356
2535	12	e1	216	1	6	2571.485	2624.321
2536	12	e1	219	1	6	2624.321	2666.562
2537	12	e1	222	1	6	2909.356	2951.797
2538	12	e1	225	1	6	2951.797	2993.525
2539	12	e1	226	1	3	3272.833	3375.359
2540	12	e1	229	1	3	3375.359	3462.962
2541	12	e1	232	1	3	3562.998	3652.112
2542	12	e1	228	1	6	3771.942	3824.43
2543	12	e1	231	1	6	3866.191	3908.312
2544	12	e1	234	1	6	4111.405	4153.219
2545	12	f1	200	1	3	382.212	482.715
2546	12	f1	203	1	3	482.715	575.732
2547	12	f1	206	1	3	681.45	769.559
2548	12	f1	209	1	3	769.559	859.73
2549	12	f1	199	1	6	959.492	1011.66
2550	12	f1	212	1	3	1011.66	1111.061
2551	12	f1	202	1	6	1272.27	1323.345
2552	12	f1	205	1	6	1323.345	1365.176
2553	12	f1	208	1	6	1612.205	1653.798
2554	12	f1	211	1	6	1653.798	1695.818
2555	12	f1	215	1	3	1977.575	2076.482
2556	12	f1	218	1	3	2076.482	2169.021
2557	12	f1	221	1	3	2288.016	2376.964
2558	12	f1	224	1	3	2376.964	2468.356
2559	12	f1	214	1	6	2571.485	2624.321
2560	12	f1	217	1	6	2624.321	2666.562
2561	12	f1	220	1	6	2909.356	2951.797
2562	12	f1	223	1	6	2951.797	2993.525
2563	12	f1	227	1	3	3272.833	3375.359
2564	12	f1	230	1	3	3375.359	3462.962
2565	12	f1	233	1	3	3562.998	3652.112
2566	12	f1	226	1	6	3771.942	3824.43
2567	12	f1	229	1	6	3866.191	3908.312
2568	12	f1	232	1	6	4111.405	4153.219
2569	12	g1	201	1	3	382.212	482.715
2570	12	g1	204	1	3	482.715	575.732
2571	12	g1	207	1	3	681.45	769.559
2572	12	g1	210	1	3	769.559	859.73
2573	12	g1	200	1	6	959.492	1011.66
2574	12	g1	213	1	3	1011.66	1111.061
2575	12	g1	203	1	6	1272.27	1323.345
2576	12	g1	206	1	6	1323.345	1365.176
2577	12	g1	209	1	6	1612.205	1653.798
2578	12	g1	212	1	6	1653.798	1695.818
2579	12	g1	216	1	3	1977.575	2076.482
2580	12	g1	219	1	3	2076.482	2169.021
2581	12	g1	222	1	3	2288.016	2376.964
2582	12	g1	225	1	3	2376.964	2468.356
2583	12	g1	215	1	6	2571.485	2624.321
2584	12	g1	218	1	6	2624.321	2666.562
2585	12	g1	221	1	6	2909.356	2951.797
2586	12	g1	224	1	6	2951.797	2993.525
2587	12	g1	228	1	3	3272.833	3375.359
2588	12	g1	231	1	3	3375.359	3462.962
2589	12	g1	234	1	3	3562.998	3652.112
2590	12	g1	227	1	6	3771.942	3824.43
2591	12	g1	230	1	6	3866.191	3908.312
2592	12	g1	233	1	6	4111.405	4153.219
2593	12	a2	199	1	7	1011.66	1313.167
2594	12	a2	201	1	7	1011.66	1313.167
2595	12	a2	200	1	7	1011.66	1313.167
2596	12	a2	202	1	7	1323.345	1622.185
2597	12	a2	204	1	7	1323.345	1622.185
2598	12	a2	203	1	7	1323.345	1622.185
2599	12	a2	208	1	7	1653.798	1954.27
2600	12	a2	210	1	7	1653.798	1954.27
2601	12	a2	209	1	7	1653.798	1954.27
2602	12	a2	199	1	11	1954.27	2285.721
2603	12	a2	201	1	11	1954.27	2285.721
2604	12	a2	200	1	11	1954.27	2285.721
2605	12	a2	205	1	11	2356.226	2696.161
2606	12	a2	207	1	11	2356.226	2696.161
2607	12	a2	206	1	11	2356.226	2696.161
2608	12	a2	217	1	7	2696.161	2998.657
2609	12	a2	219	1	7	2696.161	2998.657
2610	12	a2	218	1	7	2696.161	2998.657
2611	12	a2	223	1	7	2998.657	3307.684
2612	12	a2	225	1	7	2998.657	3307.684
2613	12	a2	224	1	7	2998.657	3307.684
2614	12	a2	211	1	11	3430.948	3778.706
2615	12	a2	213	1	11	3430.948	3778.706
2616	12	a2	212	1	11	3430.948	3778.706
2617	12	a2	226	1	7	3824.43	4119.048
2618	12	a2	228	1	7	3824.43	4119.048
2619	12	a2	227	1	7	3824.43	4119.048
2620	12	a2	232	1	7	4153.219	4450.162
2621	12	a2	234	1	7	4153.219	4450.162
2622	12	a2	233	1	7	4153.219	4450.162
2623	12	a2	217	1	11	4503.156	4834.903
2624	12	a2	219	1	11	4503.156	4834.903
2625	12	a2	218	1	11	4503.156	4834.903
2626	12	a2	223	1	11	5253.212	5592.675
2627	12	a2	225	1	11	5253.212	5592.675
2628	12	a2	224	1	11	5253.212	5592.675
2629	12	a2	226	1	11	5717.854	6048.94
2630	12	a2	228	1	11	5717.854	6048.94
2631	12	a2	227	1	11	5717.854	6048.94
2632	12	a2	229	1	11	6169.798	6503.542
2633	12	a2	231	1	11	6169.798	6503.542
2634	12	a2	230	1	11	6169.798	6503.542
2635	12	a2	232	1	11	6624.019	6957.014
2636	12	a2	234	1	11	6624.019	6957.014
2637	12	a2	233	1	11	6624.019	6957.014
2638	12	b2	205	1	7	1365.176	1666.683
2639	12	b2	207	1	7	1365.176	1666.683
2640	12	b2	206	1	7	1365.176	1666.683
2641	12	b2	211	1	7	1695.818	1994.658
2642	12	b2	213	1	7	1695.818	1994.658
2643	12	b2	212	1	7	1695.818	1994.658
2644	12	b2	202	1	11	2056.255	2399.401
2645	12	b2	204	1	11	2056.255	2399.401
2646	12	b2	203	1	11	2056.255	2399.401
2647	12	b2	214	1	7	2624.321	2921.977
2648	12	b2	216	1	7	2624.321	2921.977
2649	12	b2	215	1	7	2624.321	2921.977
2650	12	b2	220	1	7	2951.797	3261.663
2651	12	b2	222	1	7	2951.797	3261.663
2652	12	b2	221	1	7	2951.797	3261.663
2653	12	b2	208	1	11	3261.663	3607.867
2654	12	b2	210	1	11	3261.663	3607.867
2655	12	b2	209	1	11	3261.663	3607.867
2656	12	b2	214	1	11	3727.329	4056.261
2657	12	b2	216	1	11	3727.329	4056.261
2658	12	b2	215	1	11	3727.329	4056.261
2659	12	b2	229	1	7	4056.261	4358.162
2660	12	b2	231	1	7	4056.261	4358.162
2661	12	b2	230	1	7	4056.261	4358.162
2662	12	b2	220	1	11	4797.777	5135.648
2663	12	b2	222	1	11	4797.777	5135.648
2664	12	b2	221	1	11	4797.777	5135.648
2665	12	c2	199	1	8	1313.167	1377.872
2666	12	c2	201	1	8	1313.167	1377.872
2667	12	c2	200	1	8	1313.167	1377.872
2668	12	c2	202	1	8	1622.185	1687.289
2669	12	c2	204	1	8	1622.185	1687.289
2670	12	c2	203	1	8	1622.185	1687.289
2671	12	c2	199	1	10	1687.289	1754.186
2672	12	c2	201	1	10	1687.289	1754.186
2673	12	c2	200	1	10	1687.289	1754.186
2674	12	c2	208	1	8	1954.27	2018.558
2675	12	c2	210	1	8	1954.27	2018.558
2676	12	c2	209	1	8	1954.27	2018.558
2677	12	c2	211	1	8	2018.558	2082.614
2678	12	c2	213	1	8	2018.558	2082.614
2679	12	c2	212	1	8	2018.558	2082.614
2680	12	c2	205	1	10	2290.656	2356.226
2681	12	c2	207	1	10	2290.656	2356.226
2682	12	c2	206	1	10	2290.656	2356.226
2683	12	c2	214	1	8	2921.977	2986.351
2684	12	c2	216	1	8	2921.977	2986.351
2685	12	c2	215	1	8	2921.977	2986.351
2686	12	c2	217	1	8	2998.657	3063.109
2687	12	c2	219	1	8	2998.657	3063.109
2688	12	c2	218	1	8	2998.657	3063.109
2689	12	c2	208	1	10	3064.86	3127.734
2690	12	c2	210	1	10	3064.86	3127.734
2691	12	c2	209	1	10	3064.86	3127.734
2692	12	c2	220	1	8	3261.663	3326.495
2693	12	c2	222	1	8	3261.663	3326.495
2694	12	c2	221	1	8	3261.663	3326.495
2695	12	c2	211	1	10	3366.258	3430.948
2696	12	c2	213	1	10	3366.258	3430.948
2697	12	c2	212	1	10	3366.258	3430.948
2698	12	c2	214	1	10	3662.164	3727.329
2699	12	c2	216	1	10	3662.164	3727.329
2700	12	c2	215	1	10	3662.164	3727.329
2701	12	c2	226	1	8	4119.048	4183.799
2702	12	c2	228	1	8	4119.048	4183.799
2703	12	c2	227	1	8	4119.048	4183.799
2704	12	c2	229	1	8	4358.162	4422.948
2705	12	c2	231	1	8	4358.162	4422.948
2706	12	c2	230	1	8	4358.162	4422.948
2707	12	c2	217	1	10	4436.622	4503.156
2708	12	c2	219	1	10	4436.622	4503.156
2709	12	c2	218	1	10	4436.622	4503.156
2710	12	c2	220	1	10	4732.941	4797.777
2711	12	c2	222	1	10	4732.941	4797.777
2712	12	c2	221	1	10	4732.941	4797.777
2713	12	c2	223	1	10	5189.445	5253.212
2714	12	c2	225	1	10	5189.445	5253.212
2715	12	c2	224	1	10	5189.445	5253.212
2716	12	c2	226	1	10	5651.515	5717.854
2717	12	c2	228	1	10	5651.515	5717.854
2718	12	c2	227	1	10	5651.515	5717.854
2719	12	c2	229	1	10	6104.548	6169.798
2720	12	c2	231	1	10	6104.548	6169.798
2721	12	c2	230	1	10	6104.548	6169.798
2722	12	c2	232	1	10	6557.933	6624.019
2723	12	c2	234	1	10	6557.933	6624.019
2724	12	c2	233	1	10	6557.933	6624.019
2725	12	d2	205	1	8	1666.683	1731.388
2726	12	d2	207	1	8	1666.683	1731.388
2727	12	d2	206	1	8	1666.683	1731.388
2728	12	d2	202	1	10	1991.152	2056.255
2729	12	d2	204	1	10	1991.152	2056.255
2730	12	d2	203	1	10	1991.152	2056.255
2731	12	d2	223	1	8	3307.684	3374.581
2732	12	d2	225	1	8	3307.684	3374.581
2733	12	d2	224	1	8	3307.684	3374.581
2734	12	d2	232	1	8	4450.162	4514.451
2735	12	d2	234	1	8	4450.162	4514.451
2736	12	d2	233	1	8	4450.162	4514.451
2737	12	e2	200	1	9	1377.872	1478.376
2738	12	e2	201	1	9	1478.376	1583.351
2739	12	e2	199	1	9	1583.351	1684.81
2740	12	e2	203	1	9	1687.289	1787.852
2741	12	e2	204	1	9	1787.852	1889.113
2742	12	e2	202	1	9	1889.113	1991.152
2743	12	e2	206	1	9	1991.152	2090.259
2744	12	e2	207	1	9	2090.259	2190.816
2745	12	e2	205	1	9	2190.816	2290.656
2746	12	e2	200	1	12	2290.656	2343.337
2747	12	e2	201	1	12	2343.337	2396.567
2748	12	e2	199	1	12	2396.567	2448.955
2749	12	e2	203	1	12	2448.955	2501.501
2750	12	e2	204	1	12	2501.501	2554.434
2751	12	e2	202	1	12	2554.434	2607.876
2752	12	e2	209	1	9	2607.876	2704.564
2753	12	e2	206	1	12	2704.564	2757.645
2754	12	e2	207	1	12	2757.645	2810.398
2755	12	e2	205	1	12	2810.398	2862.415
2756	12	e2	210	1	9	2862.415	2962.9
2757	12	e2	208	1	9	2962.9	3064.86
2758	12	e2	212	1	9	3064.86	3165.756
2759	12	e2	213	1	9	3165.756	3268.085
2760	12	e2	211	1	9	3268.085	3366.258
2761	12	e2	215	1	9	3366.258	3465.157
2762	12	e2	216	1	9	3465.157	3563.654
2763	12	e2	214	1	9	3563.654	3662.164
2764	12	e2	209	1	12	3662.164	3715.212
2765	12	e2	210	1	12	3715.212	3768.778
2766	12	e2	208	1	12	3768.778	3821.072
2767	12	e2	212	1	12	3821.072	3873.221
2768	12	e2	213	1	12	3873.221	3926.086
2769	12	e2	211	1	12	3926.086	3978.46
2770	12	e2	218	1	9	3978.46	4079.617
2771	12	e2	215	1	12	4079.617	4132.394
2772	12	e2	216	1	12	4132.394	4185.395
2773	12	e2	214	1	12	4185.395	4238.28
2774	12	e2	219	1	9	4238.28	4338.589
2775	12	e2	217	1	9	4338.589	4436.622
2776	12	e2	221	1	9	4436.622	4535.694
2777	12	e2	222	1	9	4535.694	4635.157
2778	12	e2	220	1	9	4635.157	4732.941
2779	12	e2	224	1	9	4732.941	4833.534
2780	12	e2	225	1	9	4833.534	4934.016
2781	12	e2	218	1	12	4934.016	4987.025
2782	12	e2	219	1	12	4987.025	5039.917
2783	12	e2	217	1	12	5039.917	5092.57
2784	12	e2	223	1	9	5092.57	5189.445
2785	12	e2	221	1	12	5189.445	5242.327
2786	12	e2	222	1	12	5242.327	5295.258
2787	12	e2	220	1	12	5295.258	5347.756
2788	12	e2	227	1	9	5347.756	5450.355
2789	12	e2	228	1	9	5450.355	5551.798
2790	12	e2	226	1	9	5551.798	5651.515
2791	12	e2	224	1	12	5651.515	5704.262
2792	12	e2	225	1	12	5704.262	5755.488
2793	12	e2	223	1	12	5755.488	5807.859
2794	12	e2	230	1	9	5807.859	5908.704
2795	12	e2	231	1	9	5908.704	6007.663
2796	12	e2	229	1	9	6007.663	6104.548
2797	12	e2	227	1	12	6104.548	6157.15
2798	12	e2	228	1	12	6157.15	6210.608
2799	12	e2	226	1	12	6210.608	6263.066
2800	12	e2	233	1	9	6263.066	6361.212
2801	12	e2	234	1	9	6361.212	6458.685
2802	12	e2	232	1	9	6458.685	6557.933
2803	12	e2	230	1	12	6557.933	6610.789
2804	12	e2	231	1	12	6610.789	6664.995
2805	12	e2	229	1	12	6664.995	6718.7
2806	12	e2	233	1	12	6957.014	7009.807
2807	12	e2	234	1	12	7009.807	7063.336
2808	12	e2	232	1	12	7063.336	7117.527
2809	13	a1	237	1	1	16	317.507
2810	13	a1	236	1	1	16	317.507
2811	13	a1	235	1	1	16	317.507
2812	13	a1	235	1	5	547.819	871.713
2813	13	a1	236	1	5	547.819	871.713
2814	13	a1	237	1	5	547.819	871.713
2815	13	b1	240	1	1	40	341.507
2816	13	b1	239	1	1	40	341.507
2817	13	b1	238	1	1	40	341.507
2818	13	b1	238	1	5	642.63	966.524
2819	13	b1	239	1	5	642.63	966.524
2820	13	b1	240	1	5	642.63	966.524
2821	13	c1	237	1	2	317.507	382.212
2822	13	c1	236	1	2	317.507	382.212
2823	13	c1	235	1	2	317.507	382.212
2824	13	c1	235	1	4	482.715	547.819
2825	13	c1	236	1	4	482.715	547.819
2826	13	c1	237	1	4	482.715	547.819
2827	13	c1	238	1	4	575.732	642.63
2828	13	c1	239	1	4	575.732	642.63
2829	13	c1	240	1	4	575.732	642.63
2830	13	d1	240	1	2	341.507	406.212
2831	13	d1	239	1	2	341.507	406.212
2832	13	d1	238	1	2	341.507	406.212
2833	13	e1	235	1	3	382.212	482.715
2834	13	e1	238	1	3	482.715	575.732
2835	13	e1	237	1	6	871.713	923.748
2836	13	e1	240	1	6	966.524	1007.859
2837	13	f1	236	1	3	382.212	482.715
2838	13	f1	239	1	3	482.715	575.732
2839	13	f1	236	1	6	871.713	923.748
2840	13	f1	239	1	6	966.524	1007.859
2841	13	g1	237	1	3	382.212	482.715
2842	13	g1	240	1	3	482.715	575.732
2843	13	g1	235	1	6	871.713	923.748
2844	13	g1	238	1	6	966.524	1007.859
2845	13	a2	237	1	7	923.748	1225.254
2846	13	a2	236	1	7	923.748	1225.254
2847	13	a2	235	1	7	923.748	1225.254
2848	13	a2	237	1	11	1663.794	1987.689
2849	13	a2	236	1	11	1663.794	1987.689
2850	13	a2	235	1	11	1663.794	1987.689
2851	13	b2	240	1	7	1007.859	1309.366
2852	13	b2	239	1	7	1007.859	1309.366
2853	13	b2	238	1	7	1007.859	1309.366
2854	13	b2	240	1	11	1965.048	2288.943
2855	13	b2	239	1	11	1965.048	2288.943
2856	13	b2	238	1	11	1965.048	2288.943
2857	13	c2	237	1	8	1225.254	1289.959
2858	13	c2	236	1	8	1225.254	1289.959
2859	13	c2	235	1	8	1225.254	1289.959
2860	13	c2	240	1	8	1309.366	1374.469
2861	13	c2	239	1	8	1309.366	1374.469
2862	13	c2	238	1	8	1309.366	1374.469
2863	13	c2	237	1	10	1596.897	1663.794
2864	13	c2	236	1	10	1596.897	1663.794
2865	13	c2	235	1	10	1596.897	1663.794
2866	13	c2	240	1	10	1900.76	1965.048
2867	13	c2	239	1	10	1900.76	1965.048
2868	13	c2	238	1	10	1900.76	1965.048
2869	13	e2	235	1	9	1289.959	1390.463
2870	13	e2	236	1	9	1390.463	1495.439
2871	13	e2	237	1	9	1495.439	1596.897
2872	13	e2	238	1	9	1596.897	1697.461
2873	13	e2	239	1	9	1697.461	1798.721
2874	13	e2	240	1	9	1798.721	1900.76
2875	13	e2	235	1	12	1987.689	2039.553
2876	13	e2	236	1	12	2039.553	2090.841
2877	13	e2	237	1	12	2090.841	2142.257
2878	13	e2	238	1	12	2288.943	2340.983
2879	13	e2	239	1	12	2340.983	2393.57
2880	13	e2	240	1	12	2393.57	2445.317
2881	14	a1	243	1	1	8	309.507
2882	14	a1	241	2	1	8	309.507
2883	14	a1	242	1	1	8	309.507
2884	14	a1	249	2	1	309.507	608.347
2885	14	a1	248	1	1	309.507	608.347
2886	14	a1	246	2	1	309.507	608.347
2887	14	a1	255	2	1	608.347	908.818
2888	14	a1	254	2	1	608.347	908.818
2889	14	a1	253	2	1	608.347	908.818
2890	14	a1	247	1	5	908.818	1240.27
2891	14	a1	242	1	5	908.818	1240.27
2892	14	a1	243	1	5	908.818	1240.27
2893	14	a1	250	1	5	1240.27	1580.205
2894	14	a1	248	1	5	1240.27	1580.205
2895	14	a1	245	1	5	1240.27	1580.205
2896	14	a1	253	2	5	1580.205	1926.409
2897	14	a1	255	2	5	1580.205	1926.409
2898	14	a1	254	2	5	1580.205	1926.409
2899	14	b1	247	1	1	24	325.507
2900	14	b1	245	1	1	24	325.507
2901	14	b1	244	2	1	24	325.507
2902	14	b1	252	2	1	325.507	624.347
2903	14	b1	251	2	1	325.507	624.347
2904	14	b1	250	1	1	325.507	624.347
2905	14	b1	258	2	1	624.347	924.818
2906	14	b1	257	2	1	624.347	924.818
2907	14	b1	256	2	1	624.347	924.818
2908	14	b1	246	2	5	924.818	1256.27
2909	14	b1	244	2	5	924.818	1256.27
2910	14	b1	241	2	5	924.818	1256.27
2911	14	b1	251	2	5	1256.27	1596.205
2912	14	b1	252	2	5	1256.27	1596.205
2913	14	b1	249	2	5	1256.27	1596.205
2914	14	b1	258	2	5	1596.205	1942.409
2915	14	b1	257	2	5	1596.205	1942.409
2916	14	b1	256	2	5	1596.205	1942.409
2917	14	c1	243	1	2	309.507	374.212
2918	14	c1	241	2	2	309.507	374.212
2919	14	c1	242	1	2	309.507	374.212
2920	14	c1	241	2	4	474.715	539.819
2921	14	c1	242	1	4	474.715	539.819
2922	14	c1	243	1	4	474.715	539.819
2923	14	c1	245	1	4	572.031	638.928
2924	14	c1	244	2	4	572.031	638.928
2925	14	c1	247	1	4	572.031	638.928
2926	14	c1	252	2	2	638.928	703.217
2927	14	c1	251	2	2	638.928	703.217
2928	14	c1	250	1	2	638.928	703.217
2929	14	c1	249	2	4	767.59	831.646
2930	14	c1	248	1	4	767.59	831.646
2931	14	c1	246	2	4	767.59	831.646
2932	14	c1	251	2	4	855.142	920.712
2933	14	c1	250	1	4	855.142	920.712
2934	14	c1	252	2	4	855.142	920.712
2935	14	c1	258	2	2	924.818	989.192
2936	14	c1	257	2	2	924.818	989.192
2937	14	c1	256	2	2	924.818	989.192
2938	14	c1	253	2	4	1068.529	1132.981
2939	14	c1	255	2	4	1068.529	1132.981
2940	14	c1	254	2	4	1068.529	1132.981
2941	14	c1	258	2	4	1156.041	1218.915
2942	14	c1	257	2	4	1156.041	1218.915
2943	14	c1	256	2	4	1156.041	1218.915
2944	14	d1	247	1	2	325.507	390.212
2945	14	d1	245	1	2	325.507	390.212
2946	14	d1	244	2	2	325.507	390.212
2947	14	d1	249	2	2	608.347	673.45
2948	14	d1	248	1	2	608.347	673.45
2949	14	d1	246	2	2	608.347	673.45
2950	14	d1	255	2	2	908.818	975.716
2951	14	d1	254	2	2	908.818	975.716
2952	14	d1	253	2	2	908.818	975.716
2953	14	e1	242	1	3	374.212	474.715
2954	14	e1	244	2	3	474.715	572.031
2955	14	e1	246	2	3	673.45	762.417
2956	14	e1	250	1	3	762.417	855.142
2957	14	e1	253	2	3	975.716	1068.529
2958	14	e1	258	2	3	1068.529	1156.041
2959	14	e1	243	1	6	1240.27	1294.401
2960	14	e1	246	2	6	1294.401	1341.103
2961	14	e1	245	1	6	1580.205	1627.496
2962	14	e1	252	2	6	1627.496	1675.007
2963	14	e1	254	2	6	1926.409	1968.948
2964	14	e1	257	2	6	1968.948	2011.364
2965	14	f1	241	2	3	374.212	474.715
2966	14	f1	245	1	3	474.715	572.031
2967	14	f1	248	1	3	673.45	762.417
2968	14	f1	251	2	3	762.417	855.142
2969	14	f1	254	2	3	975.716	1064.484
2970	14	f1	256	2	3	1064.484	1153.743
2971	14	f1	242	1	6	1240.27	1293.382
2972	14	f1	241	2	6	1293.382	1339.782
2973	14	f1	248	1	6	1580.205	1627.244
2974	14	f1	249	2	6	1627.244	1673.962
2975	14	f1	255	2	6	1926.409	1969.452
2976	14	f1	258	2	6	1969.452	2011.188
2977	14	g1	243	1	3	374.212	474.715
2978	14	g1	247	1	3	474.715	567.732
2979	14	g1	249	2	3	673.45	767.59
2980	14	g1	252	2	3	767.59	854.63
2981	14	g1	255	2	3	975.716	1066.368
2982	14	g1	257	2	3	1066.368	1153.919
2983	14	g1	247	1	6	1240.27	1293.496
2984	14	g1	244	2	6	1293.496	1340.597
2985	14	g1	250	1	6	1580.205	1627.497
2986	14	g1	251	2	6	1627.497	1674.852
2987	14	g1	253	2	6	1926.409	1968.689
2988	14	g1	256	2	6	1968.689	2011.228
2989	14	a2	243	1	7	1294.401	1595.908
2990	14	a2	247	1	7	1294.401	1595.908
2991	14	a2	242	1	7	1294.401	1595.908
2992	14	a2	250	1	7	1627.497	1926.337
2993	14	a2	245	1	7	1627.497	1926.337
2994	14	a2	248	1	7	1627.497	1926.337
2995	14	a2	255	2	7	1969.452	2269.923
2996	14	a2	254	2	7	1969.452	2269.923
2997	14	a2	253	2	7	1969.452	2269.923
2998	14	a2	243	1	11	2269.923	2601.375
2999	14	a2	247	1	11	2269.923	2601.375
3000	14	a2	242	1	11	2269.923	2601.375
3001	14	a2	250	1	11	2601.375	2941.31
3002	14	a2	245	1	11	2601.375	2941.31
3003	14	a2	248	1	11	2601.375	2941.31
3004	14	a2	252	2	11	3363.001	3709.205
3005	14	a2	251	2	11	3363.001	3709.205
3006	14	a2	249	2	11	3363.001	3709.205
3007	14	a2	257	2	11	4130.309	4459.241
3008	14	a2	256	2	11	4130.309	4459.241
3009	14	a2	258	2	11	4130.309	4459.241
3010	14	b2	246	2	7	1341.103	1642.61
3011	14	b2	244	2	7	1341.103	1642.61
3012	14	b2	241	2	7	1341.103	1642.61
3013	14	b2	252	2	7	1675.007	1973.847
3014	14	b2	251	2	7	1675.007	1973.847
3015	14	b2	249	2	7	1675.007	1973.847
3016	14	b2	257	2	7	2011.364	2311.836
3017	14	b2	256	2	7	2011.364	2311.836
3018	14	b2	258	2	7	2011.364	2311.836
3019	14	b2	246	2	11	2312.472	2643.924
3020	14	b2	244	2	11	2312.472	2643.924
3021	14	b2	241	2	11	2312.472	2643.924
3022	14	b2	255	2	11	3674.488	4014.422
3023	14	b2	254	2	11	3674.488	4014.422
3024	14	b2	253	2	11	3674.488	4014.422
3025	14	c2	243	1	8	1595.908	1660.613
3026	14	c2	247	1	8	1595.908	1660.613
3027	14	c2	242	1	8	1595.908	1660.613
3028	14	c2	250	1	8	1926.337	1991.44
3029	14	c2	245	1	8	1926.337	1991.44
3030	14	c2	248	1	8	1926.337	1991.44
3031	14	c2	252	2	8	1991.44	2058.338
3032	14	c2	251	2	8	1991.44	2058.338
3033	14	c2	249	2	8	1991.44	2058.338
3034	14	c2	246	2	10	2248.184	2312.472
3035	14	c2	244	2	10	2248.184	2312.472
3036	14	c2	241	2	10	2248.184	2312.472
3037	14	c2	257	2	8	2312.472	2376.528
3038	14	c2	256	2	8	2312.472	2376.528
3039	14	c2	258	2	8	2312.472	2376.528
3040	14	c2	250	1	10	2531.48	2597.05
3041	14	c2	245	1	10	2531.48	2597.05
3042	14	c2	248	1	10	2531.48	2597.05
3043	14	c2	252	2	10	3298.628	3363.001
3044	14	c2	251	2	10	3298.628	3363.001
3045	14	c2	249	2	10	3298.628	3363.001
3046	14	c2	255	2	10	3610.036	3674.488
3047	14	c2	254	2	10	3610.036	3674.488
3048	14	c2	253	2	10	3610.036	3674.488
3049	14	c2	257	2	10	4067.434	4130.309
3050	14	c2	256	2	10	4067.434	4130.309
3051	14	c2	258	2	10	4067.434	4130.309
3052	14	d2	246	2	8	1642.61	1707.315
3053	14	d2	244	2	8	1642.61	1707.315
3054	14	d2	241	2	8	1642.61	1707.315
3055	14	d2	243	1	10	1967.55	2032.654
3056	14	d2	247	1	10	1967.55	2032.654
3057	14	d2	242	1	10	1967.55	2032.654
3058	14	d2	255	2	8	2269.923	2336.821
3059	14	d2	254	2	8	2269.923	2336.821
3060	14	d2	253	2	8	2269.923	2336.821
3061	14	e2	242	1	9	1660.613	1761.116
3062	14	e2	247	1	9	1761.116	1866.092
3063	14	e2	243	1	9	1866.092	1967.55
3064	14	e2	241	2	9	1967.55	2060.276
3065	14	e2	244	2	9	2060.276	2155.593
3066	14	e2	246	2	9	2155.593	2248.184
3067	14	e2	248	1	9	2248.184	2342.634
3068	14	e2	245	1	9	2342.634	2436.431
3069	14	e2	250	1	9	2436.431	2531.48
3070	14	e2	249	2	9	2531.48	2625.283
3071	14	e2	242	1	12	2625.283	2681.021
3072	14	e2	247	1	12	2681.021	2736.417
3073	14	e2	243	1	12	2736.417	2792.097
3074	14	e2	241	2	12	2792.097	2839.44
3075	14	e2	244	2	12	2839.44	2886.188
3076	14	e2	246	2	12	2886.188	2933.809
3077	14	e2	251	2	9	2933.809	3034.805
3078	14	e2	248	1	12	3034.805	3088.72
3079	14	e2	245	1	12	3088.72	3142.936
3080	14	e2	250	1	12	3142.936	3197.636
3081	14	e2	252	2	9	3197.636	3298.628
3082	14	e2	253	2	9	3298.628	3402.301
3083	14	e2	254	2	9	3402.301	3506.381
3084	14	e2	255	2	9	3506.381	3610.036
3085	14	e2	258	2	9	3610.036	3711.561
3086	14	e2	249	2	12	3711.561	3763.963
3087	14	e2	251	2	12	3763.963	3816.606
3088	14	e2	252	2	12	3816.606	3869.722
3089	14	e2	256	2	9	3869.722	3967.031
3090	14	e2	257	2	9	3967.031	4067.434
3091	14	e2	253	2	12	4067.434	4120.134
3092	14	e2	254	2	12	4120.134	4171.715
3093	14	e2	255	2	12	4171.715	4224.618
3094	14	e2	258	2	12	4459.241	4512.314
3095	14	e2	256	2	12	4512.314	4564.76
3096	14	e2	257	2	12	4564.76	4617.849
3097	15	a1	261	1	1	8	309.507
3098	15	a1	259	1	1	8	309.507
3099	15	a1	260	2	1	8	309.507
3100	15	a1	267	2	1	309.507	608.347
3101	15	a1	266	1	1	309.507	608.347
3102	15	a1	264	1	1	309.507	608.347
3103	15	a1	265	2	5	638.928	982.074
3104	15	a1	262	2	5	638.928	982.074
3105	15	a1	260	2	5	638.928	982.074
3106	15	a1	268	1	5	982.074	1313.525
3107	15	a1	264	1	5	982.074	1313.525
3108	15	a1	266	1	5	982.074	1313.525
3109	15	b1	265	2	1	24	325.507
3110	15	b1	263	1	1	24	325.507
3111	15	b1	262	2	1	24	325.507
3112	15	b1	270	2	1	325.507	624.347
3113	15	b1	269	2	1	325.507	624.347
3114	15	b1	268	1	1	325.507	624.347
3115	15	b1	263	1	5	638.928	982.074
3116	15	b1	261	1	5	638.928	982.074
3117	15	b1	259	1	5	638.928	982.074
3118	15	b1	270	2	5	982.074	1313.525
3119	15	b1	269	2	5	982.074	1313.525
3120	15	b1	267	2	5	982.074	1313.525
3121	15	c1	261	1	2	309.507	374.212
3122	15	c1	259	1	2	309.507	374.212
3123	15	c1	260	2	2	309.507	374.212
3124	15	c1	261	1	4	474.715	539.819
3125	15	c1	259	1	4	474.715	539.819
3126	15	c1	260	2	4	474.715	539.819
3127	15	c1	265	2	4	572.031	638.928
3128	15	c1	263	1	4	572.031	638.928
3129	15	c1	262	2	4	572.031	638.928
3130	15	c1	270	2	2	638.928	703.217
3131	15	c1	269	2	2	638.928	703.217
3132	15	c1	268	1	2	638.928	703.217
3133	15	c1	264	1	4	767.59	831.646
3134	15	c1	267	2	4	767.59	831.646
3135	15	c1	266	1	4	767.59	831.646
3136	15	c1	270	2	4	860.316	925.886
3137	15	c1	268	1	4	860.316	925.886
3138	15	c1	269	2	4	860.316	925.886
3139	15	d1	265	2	2	325.507	390.212
3140	15	d1	263	1	2	325.507	390.212
3141	15	d1	262	2	2	325.507	390.212
3142	15	d1	267	2	2	608.347	673.45
3143	15	d1	266	1	2	608.347	673.45
3144	15	d1	264	1	2	608.347	673.45
3145	15	e1	260	2	3	374.212	474.715
3146	15	e1	262	2	3	474.715	567.732
3147	15	e1	264	1	3	673.45	767.59
3148	15	e1	270	2	3	767.59	860.316
3149	15	e1	259	1	6	982.074	1036.614
3150	15	e1	265	2	6	1036.614	1082.696
3151	15	e1	267	2	6	1313.525	1355.463
3152	15	e1	268	1	6	1355.463	1402.165
3153	15	f1	259	1	3	374.212	474.715
3154	15	f1	263	1	3	474.715	567.732
3155	15	f1	266	1	3	673.45	761.559
3156	15	f1	268	1	3	761.559	851.73
3157	15	f1	261	1	6	982.074	1034.242
3158	15	f1	260	2	6	1034.242	1081.121
3159	15	f1	269	2	6	1313.525	1354.505
3160	15	f1	264	1	6	1354.505	1401.607
3161	15	g1	261	1	3	374.212	474.715
3162	15	g1	265	2	3	474.715	572.031
3163	15	g1	267	2	3	673.45	762.417
3164	15	g1	269	2	3	762.417	849.457
3165	15	g1	263	1	6	982.074	1036.454
3166	15	g1	262	2	6	1036.454	1083.316
3167	15	g1	270	2	6	1313.525	1354.416
3168	15	g1	266	1	6	1354.416	1400.816
3169	15	a2	259	1	7	1036.614	1338.121
3170	15	a2	263	1	7	1036.614	1338.121
3171	15	a2	261	1	7	1036.614	1338.121
3172	15	a2	267	2	7	1355.463	1654.303
3173	15	a2	269	2	7	1355.463	1654.303
3174	15	a2	270	2	7	1355.463	1654.303
3175	15	a2	259	1	11	1786.304	2129.449
3176	15	a2	263	1	11	1786.304	2129.449
3177	15	a2	261	1	11	1786.304	2129.449
3178	15	a2	267	2	11	2503.491	2834.943
3179	15	a2	269	2	11	2503.491	2834.943
3180	15	a2	270	2	11	2503.491	2834.943
3181	15	a2	268	1	11	2969.01	3308.944
3182	15	a2	264	1	11	2969.01	3308.944
3183	15	a2	266	1	11	2969.01	3308.944
3184	15	b2	262	2	7	1083.316	1384.823
3185	15	b2	265	2	7	1083.316	1384.823
3186	15	b2	260	2	7	1083.316	1384.823
3187	15	b2	268	1	7	1402.165	1701.005
3188	15	b2	264	1	7	1402.165	1701.005
3189	15	b2	266	1	7	1402.165	1701.005
3190	15	b2	262	2	11	2054.685	2397.83
3191	15	b2	265	2	11	2054.685	2397.83
3192	15	b2	260	2	11	2054.685	2397.83
3193	15	c2	259	1	8	1338.121	1402.825
3194	15	c2	263	1	8	1338.121	1402.825
3195	15	c2	261	1	8	1338.121	1402.825
3196	15	c2	267	2	8	1654.303	1719.407
3197	15	c2	269	2	8	1654.303	1719.407
3198	15	c2	270	2	8	1654.303	1719.407
3199	15	c2	259	1	10	1719.407	1786.304
3200	15	c2	263	1	10	1719.407	1786.304
3201	15	c2	261	1	10	1719.407	1786.304
3202	15	c2	262	2	10	1990.396	2054.685
3203	15	c2	265	2	10	1990.396	2054.685
3204	15	c2	260	2	10	1990.396	2054.685
3205	15	c2	267	2	10	2439.436	2503.491
3206	15	c2	269	2	10	2439.436	2503.491
3207	15	c2	270	2	10	2439.436	2503.491
3208	15	c2	268	1	10	2903.44	2969.01
3209	15	c2	264	1	10	2903.44	2969.01
3210	15	c2	266	1	10	2903.44	2969.01
3211	15	d2	262	2	8	1384.823	1449.528
3212	15	d2	265	2	8	1384.823	1449.528
3213	15	d2	260	2	8	1384.823	1449.528
3214	15	d2	268	1	8	1701.005	1766.109
3215	15	d2	264	1	8	1701.005	1766.109
3216	15	d2	266	1	8	1701.005	1766.109
3217	15	e2	261	1	9	1402.825	1503.329
3218	15	e2	263	1	9	1503.329	1608.305
3219	15	e2	259	1	9	1608.305	1709.763
3220	15	e2	260	2	9	1709.763	1802.488
3221	15	e2	265	2	9	1802.488	1897.806
3222	15	e2	262	2	9	1897.806	1990.396
3223	15	e2	270	2	9	1990.396	2083.129
3224	15	e2	269	2	9	2083.129	2175.464
3225	15	e2	261	1	12	2175.464	2229.53
3226	15	e2	263	1	12	2229.53	2282.954
3227	15	e2	259	1	12	2282.954	2338.043
3228	15	e2	267	2	9	2338.043	2439.436
3229	15	e2	260	2	12	2439.436	2492.09
3230	15	e2	265	2	12	2492.09	2543.725
3231	15	e2	262	2	12	2543.725	2596.338
3232	15	e2	266	1	9	2596.338	2700.576
3233	15	e2	264	1	9	2700.576	2801.698
3234	15	e2	268	1	9	2801.698	2903.44
3235	15	e2	270	2	12	2903.44	2957.256
3236	15	e2	269	2	12	2957.256	3012.06
3237	15	e2	267	2	12	3012.06	3066.585
3238	15	e2	266	1	12	3308.944	3356.654
3239	15	e2	264	1	12	3356.654	3404.35
3240	15	e2	268	1	12	3404.35	3452.176
3241	16	a1	271	3	1	0	301.507
3242	16	a1	272	1	1	0	301.507
3243	16	a1	273	2	1	0	301.507
3244	16	a1	277	3	1	301.507	600.347
3245	16	a1	278	1	1	301.507	600.347
3246	16	a1	279	2	1	301.507	600.347
3247	16	a1	285	2	1	600.347	900.818
3248	16	a1	283	3	1	600.347	900.818
3249	16	a1	284	2	1	600.347	900.818
3250	16	a1	275	2	5	900.818	1232.27
3251	16	a1	271	3	5	900.818	1232.27
3252	16	a1	273	2	5	900.818	1232.27
3253	16	a1	281	2	5	1232.27	1572.205
3254	16	a1	277	3	5	1232.27	1572.205
3255	16	a1	279	2	5	1232.27	1572.205
3256	16	a1	283	3	5	1572.205	1918.409
3257	16	a1	285	2	5	1572.205	1918.409
3258	16	a1	284	2	5	1572.205	1918.409
3259	16	b1	276	1	1	16	317.507
3260	16	b1	275	2	1	16	317.507
3261	16	b1	274	1	1	16	317.507
3262	16	b1	282	1	1	317.507	616.347
3263	16	b1	281	2	1	317.507	616.347
3264	16	b1	280	1	1	317.507	616.347
3265	16	b1	288	2	1	616.347	916.818
3266	16	b1	287	2	1	616.347	916.818
3267	16	b1	286	2	1	616.347	916.818
3268	16	b1	276	1	5	916.818	1248.27
3269	16	b1	274	1	5	916.818	1248.27
3270	16	b1	272	1	5	916.818	1248.27
3271	16	b1	282	1	5	1248.27	1588.205
3272	16	b1	280	1	5	1248.27	1588.205
3273	16	b1	278	1	5	1248.27	1588.205
3274	16	b1	287	2	5	1588.205	1934.409
3275	16	b1	288	2	5	1588.205	1934.409
3276	16	b1	286	2	5	1588.205	1934.409
3277	16	c1	271	3	2	301.507	366.212
3278	16	c1	272	1	2	301.507	366.212
3279	16	c1	273	2	2	301.507	366.212
3280	16	c1	272	1	4	466.715	531.819
3281	16	c1	271	3	4	466.715	531.819
3282	16	c1	273	2	4	466.715	531.819
3283	16	c1	275	2	4	564.031	630.928
3284	16	c1	276	1	4	564.031	630.928
3285	16	c1	274	1	4	564.031	630.928
3286	16	c1	282	1	2	630.928	695.217
3287	16	c1	281	2	2	630.928	695.217
3288	16	c1	280	1	2	630.928	695.217
3289	16	c1	278	1	4	760.874	824.929
3290	16	c1	277	3	4	760.874	824.929
3291	16	c1	279	2	4	760.874	824.929
3292	16	c1	281	2	4	856.596	922.166
3293	16	c1	282	1	4	856.596	922.166
3294	16	c1	280	1	4	856.596	922.166
3295	16	c1	288	2	2	922.166	986.54
3296	16	c1	287	2	2	922.166	986.54
3297	16	c1	286	2	2	922.166	986.54
3298	16	c1	283	3	4	1062.046	1126.498
3299	16	c1	285	2	4	1062.046	1126.498
3300	16	c1	284	2	4	1062.046	1126.498
3301	16	c1	287	2	4	1153.753	1216.627
3302	16	c1	288	2	4	1153.753	1216.627
3303	16	c1	286	2	4	1153.753	1216.627
3304	16	d1	276	1	2	317.507	382.212
3305	16	d1	275	2	2	317.507	382.212
3306	16	d1	274	1	2	317.507	382.212
3307	16	d1	277	3	2	600.347	665.45
3308	16	d1	278	1	2	600.347	665.45
3309	16	d1	279	2	2	600.347	665.45
3310	16	d1	285	2	2	900.818	967.716
3311	16	d1	283	3	2	900.818	967.716
3312	16	d1	284	2	2	900.818	967.716
3313	16	e1	273	2	3	366.212	466.715
3314	16	e1	274	1	3	466.715	564.031
3315	16	e1	279	2	3	665.45	760.874
3316	16	e1	280	1	3	760.874	856.596
3317	16	e1	284	2	3	967.716	1062.046
3318	16	e1	286	2	3	1062.046	1148.857
3319	16	e1	273	2	6	1232.27	1284.642
3320	16	e1	272	1	6	1284.642	1331.934
3321	16	e1	279	2	6	1572.205	1619.56
3322	16	e1	280	1	6	1619.56	1667.825
3323	16	e1	284	2	6	1918.409	1966.071
3324	16	e1	288	2	6	1966.071	2007.557
3325	16	f1	272	1	3	366.212	466.715
3326	16	f1	275	2	3	466.715	564.031
3327	16	f1	278	1	3	665.45	760.874
3328	16	f1	281	2	3	760.874	856.596
3329	16	f1	283	3	3	967.716	1062.046
3330	16	f1	287	2	3	1062.046	1153.753
3331	16	f1	271	3	6	1232.27	1285.842
3332	16	f1	276	1	6	1285.842	1332.881
3333	16	f1	277	3	6	1572.205	1618.923
3334	16	f1	278	1	6	1618.923	1666.961
3335	16	f1	285	2	6	1918.409	1965.625
3336	16	f1	286	2	6	1965.625	2008.106
3337	16	g1	271	3	3	366.212	466.715
3338	16	g1	276	1	3	466.715	564.031
3339	16	g1	277	3	3	665.45	760.874
3340	16	g1	282	1	3	760.874	856.596
3341	16	g1	285	2	3	967.716	1062.046
3342	16	g1	288	2	3	1062.046	1148.857
3343	16	g1	275	2	6	1232.27	1284.642
3344	16	g1	274	1	6	1284.642	1331.934
3345	16	g1	281	2	6	1572.205	1619.56
3346	16	g1	282	1	6	1619.56	1667.825
3347	16	g1	283	3	6	1918.409	1966.071
3348	16	g1	287	2	6	1966.071	2013.639
3349	16	a2	271	3	7	1285.842	1587.349
3350	16	a2	275	2	7	1285.842	1587.349
3351	16	a2	273	2	7	1285.842	1587.349
3352	16	a2	281	2	7	1619.56	1918.4
3353	16	a2	279	2	7	1619.56	1918.4
3354	16	a2	277	3	7	1619.56	1918.4
3355	16	a2	283	3	7	1966.071	2266.543
3356	16	a2	284	2	7	1966.071	2266.543
3357	16	a2	285	2	7	1966.071	2266.543
3358	16	a2	271	3	11	2266.543	2597.994
3359	16	a2	275	2	11	2266.543	2597.994
3360	16	a2	273	2	11	2266.543	2597.994
3361	16	a2	281	2	11	2597.994	2937.929
3362	16	a2	279	2	11	2597.994	2937.929
3363	16	a2	277	3	11	2597.994	2937.929
3364	16	a2	282	1	11	3328.126	3674.33
3365	16	a2	280	1	11	3328.126	3674.33
3366	16	a2	278	1	11	3328.126	3674.33
3367	16	a2	287	2	11	4070.628	4399.56
3368	16	a2	286	2	11	4070.628	4399.56
3369	16	a2	288	2	11	4070.628	4399.56
3370	16	b2	276	1	7	1332.881	1634.388
3371	16	b2	274	1	7	1332.881	1634.388
3372	16	b2	272	1	7	1332.881	1634.388
3373	16	b2	282	1	7	1667.825	1966.665
3374	16	b2	280	1	7	1667.825	1966.665
3375	16	b2	278	1	7	1667.825	1966.665
3376	16	b2	287	2	7	2013.639	2314.11
3377	16	b2	286	2	7	2013.639	2314.11
3378	16	b2	288	2	7	2013.639	2314.11
3379	16	b2	276	1	11	2314.11	2645.562
3380	16	b2	274	1	11	2314.11	2645.562
3381	16	b2	272	1	11	2314.11	2645.562
3382	16	b2	283	3	11	3614.673	3954.608
3383	16	b2	284	2	11	3614.673	3954.608
3384	16	b2	285	2	11	3614.673	3954.608
3385	16	c2	271	3	8	1587.349	1652.054
3386	16	c2	275	2	8	1587.349	1652.054
3387	16	c2	273	2	8	1587.349	1652.054
3388	16	c2	281	2	8	1918.4	1983.503
3389	16	c2	279	2	8	1918.4	1983.503
3390	16	c2	277	3	8	1918.4	1983.503
3391	16	c2	282	1	8	1983.503	2050.401
3392	16	c2	280	1	8	1983.503	2050.401
3393	16	c2	278	1	8	1983.503	2050.401
3394	16	c2	276	1	10	2231.974	2296.263
3395	16	c2	274	1	10	2231.974	2296.263
3396	16	c2	272	1	10	2231.974	2296.263
3397	16	c2	287	2	8	2314.11	2378.166
3398	16	c2	286	2	8	2314.11	2378.166
3399	16	c2	288	2	8	2314.11	2378.166
3400	16	c2	281	2	10	2519.69	2585.26
3401	16	c2	279	2	10	2519.69	2585.26
3402	16	c2	277	3	10	2519.69	2585.26
3403	16	c2	282	1	10	3263.752	3328.126
3404	16	c2	280	1	10	3263.752	3328.126
3405	16	c2	278	1	10	3263.752	3328.126
3406	16	c2	283	3	10	3550.221	3614.673
3407	16	c2	284	2	10	3550.221	3614.673
3408	16	c2	285	2	10	3550.221	3614.673
3409	16	c2	287	2	10	4007.754	4070.628
3410	16	c2	286	2	10	4007.754	4070.628
3411	16	c2	288	2	10	4007.754	4070.628
3412	16	d2	276	1	8	1634.388	1699.093
3413	16	d2	274	1	8	1634.388	1699.093
3414	16	d2	272	1	8	1634.388	1699.093
3415	16	d2	271	3	10	1950.255	2015.358
3416	16	d2	275	2	10	1950.255	2015.358
3417	16	d2	273	2	10	1950.255	2015.358
3418	16	d2	283	3	8	2266.543	2333.44
3419	16	d2	284	2	8	2266.543	2333.44
3420	16	d2	285	2	8	2266.543	2333.44
3421	16	e2	273	2	9	1652.054	1752.557
3422	16	e2	275	2	9	1752.557	1857.533
3423	16	e2	271	3	9	1857.533	1950.255
3424	16	e2	272	1	9	1950.255	2045.216
3425	16	e2	274	1	9	2045.216	2137.957
3426	16	e2	276	1	9	2137.957	2231.974
3427	16	e2	277	3	9	2231.974	2328.6
3428	16	e2	279	2	9	2328.6	2424.574
3429	16	e2	281	2	9	2424.574	2519.69
3430	16	e2	278	1	9	2519.69	2614.196
3431	16	e2	273	2	12	2614.196	2669.023
3432	16	e2	275	2	12	2669.023	2724.008
3433	16	e2	271	3	12	2724.008	2771.25
3434	16	e2	272	1	12	2771.25	2819.149
3435	16	e2	274	1	12	2819.149	2865.989
3436	16	e2	276	1	12	2865.989	2913.475
3437	16	e2	280	1	9	2913.475	3013.398
3438	16	e2	277	3	12	3013.398	3066.85
3439	16	e2	279	2	12	3066.85	3114.246
3440	16	e2	281	2	12	3114.246	3161.363
3441	16	e2	282	1	9	3161.363	3263.752
3442	16	e2	285	2	9	3263.752	3360.705
3443	16	e2	284	2	9	3360.705	3457.234
3444	16	e2	283	3	9	3457.234	3550.221
3445	16	e2	288	2	9	3550.221	3645.808
3446	16	e2	286	2	9	3645.808	3741.057
3447	16	e2	278	1	12	3741.057	3796.624
3448	16	e2	280	1	12	3796.624	3851.601
3449	16	e2	282	1	12	3851.601	3906.434
3450	16	e2	287	2	9	3906.434	4007.754
3451	16	e2	285	2	12	4007.754	4059.531
3452	16	e2	284	2	12	4059.531	4112.824
3453	16	e2	283	3	12	4112.824	4159.409
3454	16	e2	288	2	12	4399.56	4447.509
3455	16	e2	286	2	12	4447.509	4494.839
3456	16	e2	287	2	12	4494.839	4541.691
3457	17	a1	291	1	1	8	309.507
3458	17	a1	289	1	1	8	309.507
3459	17	a1	290	3	1	8	309.507
3460	17	a1	298	3	1	309.507	608.347
3461	17	a1	296	1	1	309.507	608.347
3462	17	a1	295	1	1	309.507	608.347
3463	17	a1	289	1	5	608.347	951.492
3464	17	a1	291	1	5	608.347	951.492
3465	17	a1	290	3	5	608.347	951.492
3466	17	a1	296	1	5	951.492	1282.944
3467	17	a1	298	3	5	951.492	1282.944
3468	17	a1	295	1	5	951.492	1282.944
3469	17	b1	293	1	1	24	325.507
3470	17	b1	294	3	1	24	325.507
3471	17	b1	292	1	1	24	325.507
3472	17	b1	300	1	1	325.507	624.347
3473	17	b1	299	1	1	325.507	624.347
3474	17	b1	297	1	1	325.507	624.347
3475	17	b1	294	3	5	638.928	982.074
3476	17	b1	292	1	5	638.928	982.074
3477	17	b1	293	1	5	638.928	982.074
3478	17	b1	299	1	5	982.074	1313.525
3479	17	b1	300	1	5	982.074	1313.525
3480	17	b1	297	1	5	982.074	1313.525
3481	17	c1	291	1	2	309.507	374.212
3482	17	c1	289	1	2	309.507	374.212
3483	17	c1	290	3	2	309.507	374.212
3484	17	c1	289	1	4	474.715	539.819
3485	17	c1	291	1	4	474.715	539.819
3486	17	c1	290	3	4	474.715	539.819
3487	17	c1	294	3	4	572.031	638.928
3488	17	c1	292	1	4	572.031	638.928
3489	17	c1	293	1	4	572.031	638.928
3490	17	c1	300	1	2	638.928	703.217
3491	17	c1	299	1	2	638.928	703.217
3492	17	c1	297	1	2	638.928	703.217
3493	17	c1	296	1	4	768.874	832.929
3494	17	c1	298	3	4	768.874	832.929
3495	17	c1	295	1	4	768.874	832.929
3496	17	c1	299	1	4	860.316	925.886
3497	17	c1	300	1	4	860.316	925.886
3498	17	c1	297	1	4	860.316	925.886
3499	17	d1	293	1	2	325.507	390.212
3500	17	d1	294	3	2	325.507	390.212
3501	17	d1	292	1	2	325.507	390.212
3502	17	d1	298	3	2	608.347	673.45
3503	17	d1	296	1	2	608.347	673.45
3504	17	d1	295	1	2	608.347	673.45
3505	17	e1	290	3	3	374.212	474.715
3506	17	e1	292	1	3	474.715	572.031
3507	17	e1	295	1	3	673.45	762.417
3508	17	e1	297	1	3	762.417	849.457
3509	17	e1	290	3	6	951.492	1005.873
3510	17	e1	294	3	6	1005.873	1047.681
3511	17	e1	295	1	6	1282.944	1328.927
3512	17	e1	300	1	6	1328.927	1370.758
3513	17	f1	289	1	3	374.212	474.715
3514	17	f1	294	3	3	474.715	572.031
3515	17	f1	296	1	3	673.45	768.874
3516	17	f1	300	1	3	768.874	856.521
3517	17	f1	291	1	6	951.492	1003.928
3518	17	f1	293	1	6	1003.928	1045.518
3519	17	f1	298	3	6	1282.944	1329.962
3520	17	f1	299	1	6	1329.962	1376.664
3521	17	g1	291	1	3	374.212	474.715
3522	17	g1	293	1	3	474.715	567.732
3523	17	g1	298	3	3	673.45	767.59
3524	17	g1	299	1	3	767.59	860.316
3525	17	g1	289	1	6	951.492	1003.928
3526	17	g1	292	1	6	1003.928	1045.518
3527	17	g1	296	1	6	1282.944	1323.834
3528	17	g1	297	1	6	1323.834	1365.666
3529	17	a2	290	3	7	1005.873	1307.38
3530	17	a2	291	1	7	1005.873	1307.38
3531	17	a2	289	1	7	1005.873	1307.38
3532	17	a2	298	3	7	1329.962	1628.802
3533	17	a2	295	1	7	1329.962	1628.802
3534	17	a2	296	1	7	1329.962	1628.802
3535	17	a2	290	3	11	1735.389	2078.534
3536	17	a2	291	1	11	1735.389	2078.534
3537	17	a2	289	1	11	1735.389	2078.534
3538	17	a2	298	3	11	2453.345	2784.797
3539	17	a2	295	1	11	2453.345	2784.797
3540	17	a2	296	1	11	2453.345	2784.797
3541	17	a2	299	1	11	2914.837	3254.772
3542	17	a2	300	1	11	2914.837	3254.772
3543	17	a2	297	1	11	2914.837	3254.772
3544	17	b2	294	3	7	1047.681	1349.188
3545	17	b2	293	1	7	1047.681	1349.188
3546	17	b2	292	1	7	1047.681	1349.188
3547	17	b2	299	1	7	1376.664	1675.504
3548	17	b2	300	1	7	1376.664	1675.504
3549	17	b2	297	1	7	1376.664	1675.504
3550	17	b2	294	3	11	2014.189	2357.335
3551	17	b2	293	1	11	2014.189	2357.335
3552	17	b2	292	1	11	2014.189	2357.335
3553	17	c2	290	3	8	1307.38	1372.084
3554	17	c2	291	1	8	1307.38	1372.084
3555	17	c2	289	1	8	1307.38	1372.084
3556	17	c2	298	3	8	1628.802	1693.906
3557	17	c2	295	1	8	1628.802	1693.906
3558	17	c2	296	1	8	1628.802	1693.906
3559	17	c2	299	1	8	1693.906	1760.803
3560	17	c2	300	1	8	1693.906	1760.803
3561	17	c2	297	1	8	1693.906	1760.803
3562	17	c2	294	3	10	1949.901	2014.189
3563	17	c2	293	1	10	1949.901	2014.189
3564	17	c2	292	1	10	1949.901	2014.189
3565	17	c2	298	3	10	2389.29	2453.345
3566	17	c2	295	1	10	2389.29	2453.345
3567	17	c2	296	1	10	2389.29	2453.345
3568	17	c2	299	1	10	2849.267	2914.837
3569	17	c2	300	1	10	2849.267	2914.837
3570	17	c2	297	1	10	2849.267	2914.837
3571	17	d2	294	3	8	1349.188	1413.893
3572	17	d2	293	1	8	1349.188	1413.893
3573	17	d2	292	1	8	1349.188	1413.893
3574	17	d2	290	3	10	1670.285	1735.389
3575	17	d2	291	1	10	1670.285	1735.389
3576	17	d2	289	1	10	1670.285	1735.389
3577	17	e2	289	1	9	1372.084	1472.588
3578	17	e2	291	1	9	1472.588	1577.564
3579	17	e2	290	3	9	1577.564	1670.285
3580	17	e2	292	1	9	1670.285	1765.247
3581	17	e2	293	1	9	1765.247	1857.987
3582	17	e2	294	3	9	1857.987	1949.901
3583	17	e2	296	1	9	1949.901	2043.107
3584	17	e2	295	1	9	2043.107	2139.135
3585	17	e2	289	1	12	2139.135	2191.473
3586	17	e2	291	1	12	2191.473	2243.873
3587	17	e2	290	3	12	2243.873	2291.064
3588	17	e2	298	3	9	2291.064	2389.29
3589	17	e2	292	1	12	2389.29	2444.173
3590	17	e2	293	1	12	2444.173	2499.906
3591	17	e2	294	3	12	2499.906	2547.337
3592	17	e2	297	1	9	2547.337	2648.313
3593	17	e2	300	1	9	2648.313	2749.909
3594	17	e2	299	1	9	2749.909	2849.267
3595	17	e2	296	1	12	2849.267	2901.965
3596	17	e2	295	1	12	2901.965	2954.384
3597	17	e2	298	3	12	2954.384	3002.093
3598	17	e2	297	1	12	3254.772	3302.229
3599	17	e2	300	1	12	3302.229	3349.675
3600	17	e2	299	1	12	3349.675	3396.342
3601	18	a1	303	1	1	8	309.507
3602	18	a1	301	1	1	8	309.507
3603	18	a1	302	2	1	8	309.507
3604	18	a1	309	2	1	309.507	608.347
3605	18	a1	308	1	1	309.507	608.347
3606	18	a1	306	1	1	309.507	608.347
3607	18	a1	315	1	1	608.347	908.818
3608	18	a1	314	2	1	608.347	908.818
3609	18	a1	313	1	1	608.347	908.818
3610	18	a1	307	2	5	908.818	1240.27
3611	18	a1	304	2	5	908.818	1240.27
3612	18	a1	302	2	5	908.818	1240.27
3613	18	a1	310	1	5	1240.27	1580.205
3614	18	a1	306	1	5	1240.27	1580.205
3615	18	a1	308	1	5	1240.27	1580.205
3616	18	a1	315	1	5	1580.205	1926.409
3617	18	a1	313	1	5	1580.205	1926.409
3618	18	a1	311	1	5	1580.205	1926.409
3619	18	b1	307	2	1	24	325.507
3620	18	b1	305	1	1	24	325.507
3621	18	b1	304	2	1	24	325.507
3622	18	b1	311	1	1	325.507	624.347
3623	18	b1	312	2	1	325.507	624.347
3624	18	b1	310	1	1	325.507	624.347
3625	18	b1	318	2	1	624.347	924.818
3626	18	b1	317	2	1	624.347	924.818
3627	18	b1	316	2	1	624.347	924.818
3628	18	b1	305	1	5	924.818	1256.27
3629	18	b1	303	1	5	924.818	1256.27
3630	18	b1	301	1	5	924.818	1256.27
3631	18	b1	314	2	5	1256.27	1596.205
3632	18	b1	312	2	5	1256.27	1596.205
3633	18	b1	309	2	5	1256.27	1596.205
3634	18	b1	317	2	5	1596.205	1942.409
3635	18	b1	316	2	5	1596.205	1942.409
3636	18	b1	318	2	5	1596.205	1942.409
3637	18	c1	303	1	2	309.507	374.212
3638	18	c1	301	1	2	309.507	374.212
3639	18	c1	302	2	2	309.507	374.212
3640	18	c1	303	1	4	474.715	539.819
3641	18	c1	301	1	4	474.715	539.819
3642	18	c1	302	2	4	474.715	539.819
3643	18	c1	307	2	4	572.031	638.928
3644	18	c1	305	1	4	572.031	638.928
3645	18	c1	304	2	4	572.031	638.928
3646	18	c1	311	1	2	638.928	703.217
3647	18	c1	312	2	2	638.928	703.217
3648	18	c1	310	1	2	638.928	703.217
3649	18	c1	306	1	4	767.59	831.646
3650	18	c1	309	2	4	767.59	831.646
3651	18	c1	308	1	4	767.59	831.646
3652	18	c1	311	1	4	854.63	920.201
3653	18	c1	310	1	4	854.63	920.201
3654	18	c1	312	2	4	854.63	920.201
3655	18	c1	318	2	2	924.818	989.192
3656	18	c1	317	2	2	924.818	989.192
3657	18	c1	316	2	2	924.818	989.192
3658	18	c1	314	2	4	1071.437	1135.89
3659	18	c1	315	1	4	1071.437	1135.89
3660	18	c1	313	1	4	1071.437	1135.89
3661	18	c1	317	2	4	1162.671	1225.545
3662	18	c1	316	2	4	1162.671	1225.545
3663	18	c1	318	2	4	1162.671	1225.545
3664	18	d1	307	2	2	325.507	390.212
3665	18	d1	305	1	2	325.507	390.212
3666	18	d1	304	2	2	325.507	390.212
3667	18	d1	309	2	2	608.347	673.45
3668	18	d1	308	1	2	608.347	673.45
3669	18	d1	306	1	2	608.347	673.45
3670	18	d1	315	1	2	908.818	975.716
3671	18	d1	314	2	2	908.818	975.716
3672	18	d1	313	1	2	908.818	975.716
3673	18	e1	302	2	3	374.212	474.715
3674	18	e1	304	2	3	474.715	567.732
3675	18	e1	306	1	3	673.45	767.59
3676	18	e1	311	1	3	767.59	854.63
3677	18	e1	313	1	3	975.716	1066.368
3678	18	e1	316	2	3	1066.368	1160.697
3679	18	e1	302	2	6	1240.27	1291.345
3680	18	e1	301	1	6	1291.345	1337.745
3681	18	e1	308	1	6	1580.205	1622.38
3682	18	e1	314	2	6	1622.38	1669.736
3683	18	e1	311	1	6	1926.409	1974.673
3684	18	e1	317	2	6	1974.673	2022.336
3685	18	f1	301	1	3	374.212	474.715
3686	18	f1	305	1	3	474.715	567.732
3687	18	f1	308	1	3	673.45	761.559
3688	18	f1	310	1	3	761.559	851.73
3689	18	f1	314	2	3	975.716	1071.437
3690	18	f1	318	2	3	1071.437	1158.989
3691	18	f1	304	2	6	1240.27	1291.455
3692	18	f1	303	1	6	1291.455	1338.556
3693	18	f1	306	1	6	1580.205	1621.798
3694	18	f1	309	2	6	1621.798	1669.089
3695	18	f1	313	1	6	1926.409	1973.92
3696	18	f1	318	2	6	1973.92	2021.111
3697	18	g1	303	1	3	374.212	474.715
3698	18	g1	307	2	3	474.715	572.031
3699	18	g1	309	2	3	673.45	762.417
3700	18	g1	312	2	3	762.417	849.457
3701	18	g1	315	1	3	975.716	1069.887
3702	18	g1	317	2	3	1069.887	1162.671
3703	18	g1	307	2	6	1240.27	1292.369
3704	18	g1	305	1	6	1292.369	1339.071
3705	18	g1	310	1	6	1580.205	1622.225
3706	18	g1	312	2	6	1622.225	1668.943
3707	18	g1	315	1	6	1926.409	1974.447
3708	18	g1	316	2	6	1974.447	2021.663
3709	18	a2	307	2	7	1292.369	1593.876
3710	18	a2	304	2	7	1292.369	1593.876
3711	18	a2	302	2	7	1292.369	1593.876
3712	18	a2	308	1	7	1622.38	1921.22
3713	18	a2	310	1	7	1622.38	1921.22
3714	18	a2	306	1	7	1622.38	1921.22
3715	18	a2	311	1	7	1974.673	2275.145
3716	18	a2	315	1	7	1974.673	2275.145
3717	18	a2	313	1	7	1974.673	2275.145
3718	18	a2	307	2	11	2275.145	2606.597
3719	18	a2	304	2	11	2275.145	2606.597
3720	18	a2	302	2	11	2275.145	2606.597
3721	18	a2	308	1	11	2606.597	2946.531
3722	18	a2	310	1	11	2606.597	2946.531
3723	18	a2	306	1	11	2606.597	2946.531
3724	18	a2	314	2	11	3349.527	3695.731
3725	18	a2	309	2	11	3349.527	3695.731
3726	18	a2	312	2	11	3349.527	3695.731
3727	18	a2	317	2	11	4078.893	4407.825
3728	18	a2	316	2	11	4078.893	4407.825
3729	18	a2	318	2	11	4078.893	4407.825
3730	18	b2	305	1	7	1339.071	1640.578
3731	18	b2	303	1	7	1339.071	1640.578
3732	18	b2	301	1	7	1339.071	1640.578
3733	18	b2	314	2	7	1669.736	1968.576
3734	18	b2	309	2	7	1669.736	1968.576
3735	18	b2	312	2	7	1669.736	1968.576
3736	18	b2	317	2	7	2022.336	2322.807
3737	18	b2	316	2	7	2022.336	2322.807
3738	18	b2	318	2	7	2022.336	2322.807
3739	18	b2	305	1	11	2322.807	2654.259
3740	18	b2	303	1	11	2322.807	2654.259
3741	18	b2	301	1	11	2322.807	2654.259
3742	18	b2	311	1	11	3638.555	3978.49
3743	18	b2	315	1	11	3638.555	3978.49
3744	18	b2	313	1	11	3638.555	3978.49
3745	18	c2	307	2	8	1593.876	1658.58
3746	18	c2	304	2	8	1593.876	1658.58
3747	18	c2	302	2	8	1593.876	1658.58
3748	18	c2	308	1	8	1921.22	1986.324
3749	18	c2	310	1	8	1921.22	1986.324
3750	18	c2	306	1	8	1921.22	1986.324
3751	18	c2	314	2	8	1986.324	2053.221
3752	18	c2	309	2	8	1986.324	2053.221
3753	18	c2	312	2	8	1986.324	2053.221
3754	18	c2	305	1	10	2246.151	2310.44
3755	18	c2	303	1	10	2246.151	2310.44
3756	18	c2	301	1	10	2246.151	2310.44
3757	18	c2	317	2	8	2322.807	2386.863
3758	18	c2	316	2	8	2322.807	2386.863
3759	18	c2	318	2	8	2322.807	2386.863
3760	18	c2	308	1	10	2525.369	2590.939
3761	18	c2	310	1	10	2525.369	2590.939
3762	18	c2	306	1	10	2525.369	2590.939
3763	18	c2	314	2	10	3285.153	3349.527
3764	18	c2	309	2	10	3285.153	3349.527
3765	18	c2	312	2	10	3285.153	3349.527
3766	18	c2	311	1	10	3574.103	3638.555
3767	18	c2	315	1	10	3574.103	3638.555
3768	18	c2	313	1	10	3574.103	3638.555
3769	18	c2	317	2	10	4016.018	4078.893
3770	18	c2	316	2	10	4016.018	4078.893
3771	18	c2	318	2	10	4016.018	4078.893
3772	18	d2	305	1	8	1640.578	1705.283
3773	18	d2	303	1	8	1640.578	1705.283
3774	18	d2	301	1	8	1640.578	1705.283
3775	18	d2	307	2	10	1965.518	2030.622
3776	18	d2	304	2	10	1965.518	2030.622
3777	18	d2	302	2	10	1965.518	2030.622
3778	18	d2	311	1	8	2275.145	2342.042
3779	18	d2	315	1	8	2275.145	2342.042
3780	18	d2	313	1	8	2275.145	2342.042
3781	18	e2	302	2	9	1658.58	1759.084
3782	18	e2	304	2	9	1759.084	1864.06
3783	18	e2	307	2	9	1864.06	1965.518
3784	18	e2	301	1	9	1965.518	2058.244
3785	18	e2	303	1	9	2058.244	2153.561
3786	18	e2	305	1	9	2153.561	2246.151
3787	18	e2	306	1	9	2246.151	2338.884
3788	18	e2	310	1	9	2338.884	2431.219
3789	18	e2	308	1	9	2431.219	2525.369
3790	18	e2	312	2	9	2525.369	2618.925
3791	18	e2	302	2	12	2618.925	2672.476
3792	18	e2	304	2	12	2672.476	2725.397
3793	18	e2	307	2	12	2725.397	2777.766
3794	18	e2	301	1	12	2777.766	2824.578
3795	18	e2	303	1	12	2824.578	2872.368
3796	18	e2	305	1	12	2872.368	2920.144
3797	18	e2	309	2	9	2920.144	3021.12
3798	18	e2	306	1	12	3021.12	3075.087
3799	18	e2	310	1	12	3075.087	3128.935
3800	18	e2	308	1	12	3128.935	3183.769
3801	18	e2	314	2	9	3183.769	3285.153
3802	18	e2	313	1	9	3285.153	3381.341
3803	18	e2	315	1	9	3381.341	3477.934
3804	18	e2	311	1	9	3477.934	3574.103
3805	18	e2	318	2	9	3574.103	3667.09
3806	18	e2	316	2	9	3667.09	3760.089
3807	18	e2	312	2	12	3760.089	3813.137
3808	18	e2	309	2	12	3813.137	3866.703
3809	18	e2	314	2	12	3866.703	3918.997
3810	18	e2	317	2	9	3918.997	4016.018
3811	18	e2	313	1	12	4016.018	4070.694
3812	18	e2	315	1	12	4070.694	4124.261
3813	18	e2	311	1	12	4124.261	4179.308
3814	18	e2	318	2	12	4407.825	4454.372
3815	18	e2	316	2	12	4454.372	4502.169
3816	18	e2	317	2	12	4502.169	4549.307
\.


--
-- Data for Name: process_step; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.process_step (route_id, step_id, step_name, operation_type, machine_type_id) FROM stdin;
1	1	Step 1	Diffusion	1
1	2	Step 2	Implantation	2
1	3	Step 3	Lithography	3
1	4	Step 4	Implantation	2
1	5	Step 5	Diffusion	1
1	6	Step 6	Lithography	3
1	7	Step 7	Diffusion	1
1	8	Step 8	Implantation	2
1	9	Step 9	Lithography	3
1	10	Step 10	Implantation	2
1	11	Step 11	Diffusion	1
1	12	Step 12	Lithography	3
2	1	Step 1	Diffusion	1
2	2	Step 2	Implantation	2
2	3	Step 3	Lithography	3
2	4	Step 4	Implantation	2
2	5	Step 5	Diffusion	1
2	6	Step 6	Lithography	3
2	7	Step 7	Diffusion	1
2	8	Step 8	Implantation	2
2	9	Step 9	Lithography	3
2	10	Step 10	Implantation	2
2	11	Step 11	Diffusion	1
2	12	Step 12	Lithography	3
3	1	Step 1	Diffusion	1
3	2	Step 2	Implantation	2
3	3	Step 3	Lithography	3
3	4	Step 4	Implantation	2
3	5	Step 5	Diffusion	1
3	6	Step 6	Lithography	3
3	7	Step 7	Diffusion	1
3	8	Step 8	Implantation	2
3	9	Step 9	Lithography	3
3	10	Step 10	Implantation	2
3	11	Step 11	Diffusion	1
3	12	Step 12	Lithography	3
\.


--
-- Data for Name: product; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product (product_id, product_name) FROM stdin;
1	Pa
2	Pb
3	TW
\.


--
-- Data for Name: route; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.route (route_id, product_id, route_version) FROM stdin;
1	1	v1
2	2	v1
3	3	v1
\.


--
-- Data for Name: simulation_run; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.simulation_run (run_id, run_name, run_timestamp, scenario_params, model_version, end_time, created_at) FROM stdin;
1	0-18-0-664	2026-11-22 21:55:41.282768	\N	DEVS-Suite	4394.907	2026-11-22 21:55:41.282768
2	0-6-0-235	2026-11-22 21:55:41.672	\N	DEVS-Suite	2453.317	2026-11-22 21:55:41.672
3	0-9-3-484	2026-11-22 21:55:41.809665	\N	DEVS-Suite	3387.503	2026-11-22 21:55:41.809665
4	12-18-6-1541	2026-11-22 21:55:42.07376	\N	DEVS-Suite	7318.611	2026-11-22 21:55:42.07376
5	12-24-0-1417	2026-11-22 21:55:42.878388	\N	DEVS-Suite	7391.519	2026-11-22 21:55:42.878388
6	12-6-0-729	2026-11-22 21:55:43.635164	\N	DEVS-Suite	4579.03	2026-11-22 21:55:43.635164
7	18-0-0-665	2026-11-22 21:55:44.019383	\N	DEVS-Suite	4373.358	2026-11-22 21:55:44.019383
8	2-3-1-240	2026-11-22 21:55:44.401736	\N	DEVS-Suite	2481.095	2026-11-22 21:55:44.401736
9	27-0-9-1496	2026-11-22 21:55:44.561333	\N	DEVS-Suite	6924.349	2026-11-22 21:55:44.561333
10	3-2-1-241	2026-11-22 21:55:45.37318	\N	DEVS-Suite	2488.432	2026-11-22 21:55:45.37318
11	3-3-0-256	2026-11-22 21:55:45.505966	\N	DEVS-Suite	2504.096	2026-11-22 21:55:45.505966
12	36-0-0-1307	2026-11-22 21:55:45.636444	\N	DEVS-Suite	7117.527	2026-11-22 21:55:45.636444
13	6-0-0-235	2026-11-22 21:55:46.391841	\N	DEVS-Suite	2445.317	2026-11-22 21:55:46.391841
14	6-12-0-760	2026-11-22 21:55:46.543126	\N	DEVS-Suite	4617.849	2026-11-22 21:55:46.543126
15	6-6-0-508	2026-11-22 21:55:46.939068	\N	DEVS-Suite	3452.176	2026-11-22 21:55:46.939068
16	6-9-3-701	2026-11-22 21:55:47.199025	\N	DEVS-Suite	4541.691	2026-11-22 21:55:47.199025
17	9-0-3-501	2026-11-22 21:55:47.58921	\N	DEVS-Suite	3396.342	2026-11-22 21:55:47.58921
18	9-9-0-774	2026-11-22 21:55:47.848382	\N	DEVS-Suite	4549.307	2026-11-22 21:55:47.848382
\.


--
-- Data for Name: state_interval; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.state_interval (state_id, machine_id, run_id, state_code, state_start_time, state_end_time) FROM stdin;
1	a1	1	IDLE	0	24
2	a1	1	LOADING	24	45.462
3	a1	1	BUSY	45.462	279.689
4	a1	1	UNLOADING	279.689	323.448
5	a1	1	TRANSPORTING	323.448	325.507
6	a1	1	LOADING	325.507	345.82
7	a1	1	BUSY	345.82	579.33
8	a1	1	UNLOADING	579.33	622.306
9	a1	1	TRANSPORTING	622.306	624.347
10	a1	1	LOADING	624.347	644.703
11	a1	1	BUSY	644.703	924.536
12	a1	1	UNLOADING	924.536	965.468
13	a1	1	TRANSPORTING	965.468	967.492
14	a1	1	LOADING	967.492	988.419
15	a1	1	BUSY	988.419	1254.721
16	a1	1	UNLOADING	1254.721	1296.752
17	a1	1	TRANSPORTING	1296.752	1298.944
18	a1	1	LOADING	1298.944	1320.12
19	a1	1	BUSY	1320.12	1562.876
20	a1	1	UNLOADING	1562.876	1606.809
21	a1	1	TRANSPORTING	1606.809	1608.811
22	a1	1	IDLE	1608.811	1835.138
23	a1	1	LOADING	1835.138	1856.585
24	a1	1	BUSY	1856.585	2136.756
25	a1	1	UNLOADING	2136.756	2179.224
26	a1	1	TRANSPORTING	2179.224	2181.342
27	a1	1	IDLE	2181.342	4394.907
28	b1	1	IDLE	0	60
29	b1	1	LOADING	60	81.462
30	b1	1	BUSY	81.462	315.689
31	b1	1	UNLOADING	315.689	359.448
32	b1	1	TRANSPORTING	359.448	361.507
33	b1	1	LOADING	361.507	381.82
34	b1	1	BUSY	381.82	615.33
35	b1	1	UNLOADING	615.33	658.306
36	b1	1	TRANSPORTING	658.306	660.347
37	b1	1	LOADING	660.347	680.703
38	b1	1	BUSY	680.703	960.536
39	b1	1	UNLOADING	960.536	1001.468
40	b1	1	TRANSPORTING	1001.468	1003.492
41	b1	1	LOADING	1003.492	1024.419
42	b1	1	BUSY	1024.419	1290.721
43	b1	1	UNLOADING	1290.721	1332.752
44	b1	1	TRANSPORTING	1332.752	1334.944
45	b1	1	LOADING	1334.944	1356.12
46	b1	1	BUSY	1356.12	1598.876
47	b1	1	UNLOADING	1598.876	1642.809
48	b1	1	TRANSPORTING	1642.809	1644.811
49	b1	1	IDLE	1644.811	1920.909
50	b1	1	LOADING	1920.909	1942.355
51	b1	1	BUSY	1942.355	2222.526
52	b1	1	UNLOADING	2222.526	2264.994
53	b1	1	TRANSPORTING	2264.994	2267.113
54	b1	1	IDLE	2267.113	4394.907
55	c1	1	IDLE	0	325.507
56	c1	1	LOADING	325.507	341.603
57	c1	1	BUSY	341.603	372.833
58	c1	1	UNLOADING	372.833	388.145
59	c1	1	TRANSPORTING	388.145	390.212
60	c1	1	IDLE	390.212	490.715
61	c1	1	LOADING	490.715	507.167
62	c1	1	BUSY	507.167	537.185
63	c1	1	UNLOADING	537.185	553.631
64	c1	1	TRANSPORTING	553.631	555.819
65	c1	1	IDLE	555.819	583.732
66	c1	1	LOADING	583.732	600.153
67	c1	1	BUSY	600.153	632.964
68	c1	1	UNLOADING	632.964	648.56
69	c1	1	TRANSPORTING	648.56	650.63
70	c1	1	IDLE	650.63	660.347
71	c1	1	LOADING	660.347	675.788
72	c1	1	BUSY	675.788	707.307
73	c1	1	UNLOADING	707.307	722.481
74	c1	1	TRANSPORTING	722.481	724.635
75	c1	1	IDLE	724.635	777.559
76	c1	1	LOADING	777.559	793.549
77	c1	1	BUSY	793.549	824.019
78	c1	1	UNLOADING	824.019	839.587
79	c1	1	TRANSPORTING	839.587	841.615
80	c1	1	IDLE	841.615	867.73
81	c1	1	LOADING	867.73	883.772
82	c1	1	BUSY	883.772	916.188
83	c1	1	UNLOADING	916.188	931.196
84	c1	1	TRANSPORTING	931.196	933.3
85	c1	1	IDLE	933.3	1608.811
86	c1	1	LOADING	1608.811	1624.927
87	c1	1	BUSY	1624.927	1655.353
88	c1	1	UNLOADING	1655.353	1671.075
89	c1	1	TRANSPORTING	1671.075	1673.184
90	c1	1	IDLE	1673.184	1770.686
91	c1	1	LOADING	1770.686	1786.552
92	c1	1	BUSY	1786.552	1817.166
93	c1	1	UNLOADING	1817.166	1833.102
94	c1	1	TRANSPORTING	1833.102	1835.138
95	c1	1	IDLE	1835.138	1858.034
96	c1	1	LOADING	1858.034	1873.05
97	c1	1	BUSY	1873.05	1903.533
98	c1	1	UNLOADING	1903.533	1918.801
99	c1	1	TRANSPORTING	1918.801	1920.909
100	c1	1	IDLE	1920.909	4394.907
101	d1	1	IDLE	0	361.507
102	d1	1	LOADING	361.507	377.603
103	d1	1	BUSY	377.603	408.833
104	d1	1	UNLOADING	408.833	424.145
105	d1	1	TRANSPORTING	424.145	426.212
106	d1	1	IDLE	426.212	624.347
107	d1	1	LOADING	624.347	640.798
108	d1	1	BUSY	640.798	670.817
109	d1	1	UNLOADING	670.817	687.262
110	d1	1	TRANSPORTING	687.262	689.45
111	d1	1	IDLE	689.45	1644.811
112	d1	1	LOADING	1644.811	1661.231
113	d1	1	BUSY	1661.231	1694.043
114	d1	1	UNLOADING	1694.043	1709.638
115	d1	1	TRANSPORTING	1709.638	1711.708
116	d1	1	IDLE	1711.708	4394.907
117	e1	1	IDLE	0	390.212
118	e1	1	SETUP	390.212	402.704
119	e1	1	LOADING	402.704	412.911
120	e1	1	BUSY	412.911	469.741
121	e1	1	UNLOADING	469.741	480.709
122	e1	1	TRANSPORTING	480.709	490.715
123	e1	1	LOADING	490.715	501.679
124	e1	1	BUSY	501.679	561.848
125	e1	1	UNLOADING	561.848	572.795
126	e1	1	TRANSPORTING	572.795	583.732
127	e1	1	IDLE	583.732	689.45
128	e1	1	LOADING	689.45	699.847
129	e1	1	BUSY	699.847	756.759
130	e1	1	UNLOADING	756.759	767.053
131	e1	1	TRANSPORTING	767.053	777.559
132	e1	1	LOADING	777.559	787.675
133	e1	1	BUSY	787.675	846.913
134	e1	1	UNLOADING	846.913	857.573
135	e1	1	TRANSPORTING	857.573	867.73
136	e1	1	IDLE	867.73	967.492
137	e1	1	SETUP	967.492	977.632
138	e1	1	LOADING	977.632	988.327
139	e1	1	BUSY	988.327	999.132
140	e1	1	UNLOADING	999.132	1009.137
141	e1	1	TRANSPORTING	1009.137	1019.66
142	e1	1	LOADING	1019.66	1030.404
143	e1	1	BUSY	1030.404	1040.546
144	e1	1	UNLOADING	1040.546	1051.028
145	e1	1	TRANSPORTING	1051.028	1061.573
146	e1	1	IDLE	1061.573	1298.944
147	e1	1	LOADING	1298.944	1309.521
148	e1	1	BUSY	1309.521	1319.726
149	e1	1	UNLOADING	1319.726	1330.349
150	e1	1	TRANSPORTING	1330.349	1340.534
151	e1	1	LOADING	1340.534	1350.545
152	e1	1	BUSY	1350.545	1360.706
153	e1	1	UNLOADING	1360.706	1370.884
154	e1	1	TRANSPORTING	1370.884	1381.424
155	e1	1	IDLE	1381.424	1673.184
156	e1	1	SETUP	1673.184	1683.43
157	e1	1	LOADING	1683.43	1693.824
158	e1	1	BUSY	1693.824	1750.021
159	e1	1	UNLOADING	1750.021	1760.453
160	e1	1	TRANSPORTING	1760.453	1770.686
161	e1	1	LOADING	1770.686	1781.576
162	e1	1	BUSY	1781.576	1836.787
163	e1	1	UNLOADING	1836.787	1847.379
164	e1	1	TRANSPORTING	1847.379	1858.034
165	e1	1	IDLE	1858.034	2181.342
166	e1	1	SETUP	2181.342	2191.995
167	e1	1	LOADING	2191.995	2202.979
168	e1	1	BUSY	2202.979	2213.186
169	e1	1	UNLOADING	2213.186	2223.561
170	e1	1	TRANSPORTING	2223.561	2234.024
171	e1	1	IDLE	2234.024	2267.113
172	e1	1	LOADING	2267.113	2277.446
173	e1	1	BUSY	2277.446	2287.889
174	e1	1	UNLOADING	2287.889	2298.394
175	e1	1	TRANSPORTING	2298.394	2309.393
176	e1	1	IDLE	2309.393	4394.907
177	f1	1	IDLE	0	390.212
178	f1	1	SETUP	390.212	402.704
179	f1	1	LOADING	402.704	412.911
180	f1	1	BUSY	412.911	469.741
181	f1	1	UNLOADING	469.741	480.709
182	f1	1	TRANSPORTING	480.709	490.715
183	f1	1	LOADING	490.715	501.679
184	f1	1	BUSY	501.679	561.848
185	f1	1	UNLOADING	561.848	572.795
186	f1	1	TRANSPORTING	572.795	583.732
187	f1	1	IDLE	583.732	689.45
188	f1	1	LOADING	689.45	699.847
189	f1	1	BUSY	699.847	756.759
190	f1	1	UNLOADING	756.759	767.053
191	f1	1	TRANSPORTING	767.053	777.559
192	f1	1	LOADING	777.559	787.675
193	f1	1	BUSY	787.675	846.913
194	f1	1	UNLOADING	846.913	857.573
195	f1	1	TRANSPORTING	857.573	867.73
196	f1	1	IDLE	867.73	967.492
197	f1	1	SETUP	967.492	977.632
198	f1	1	LOADING	977.632	988.327
199	f1	1	BUSY	988.327	999.132
200	f1	1	UNLOADING	999.132	1009.137
201	f1	1	TRANSPORTING	1009.137	1019.66
202	f1	1	LOADING	1019.66	1030.404
203	f1	1	BUSY	1030.404	1040.546
204	f1	1	UNLOADING	1040.546	1051.028
205	f1	1	TRANSPORTING	1051.028	1061.573
206	f1	1	IDLE	1061.573	1298.944
207	f1	1	LOADING	1298.944	1309.521
208	f1	1	BUSY	1309.521	1319.726
209	f1	1	UNLOADING	1319.726	1330.349
210	f1	1	TRANSPORTING	1330.349	1340.534
211	f1	1	LOADING	1340.534	1350.545
212	f1	1	BUSY	1350.545	1360.706
213	f1	1	UNLOADING	1360.706	1370.884
214	f1	1	TRANSPORTING	1370.884	1381.424
215	f1	1	IDLE	1381.424	1673.184
216	f1	1	SETUP	1673.184	1683.43
217	f1	1	LOADING	1683.43	1693.824
218	f1	1	BUSY	1693.824	1750.021
219	f1	1	UNLOADING	1750.021	1760.453
220	f1	1	TRANSPORTING	1760.453	1770.686
221	f1	1	LOADING	1770.686	1781.576
222	f1	1	BUSY	1781.576	1836.787
223	f1	1	UNLOADING	1836.787	1847.379
224	f1	1	TRANSPORTING	1847.379	1858.034
225	f1	1	IDLE	1858.034	2181.342
226	f1	1	SETUP	2181.342	2191.995
227	f1	1	LOADING	2191.995	2202.979
228	f1	1	BUSY	2202.979	2213.186
229	f1	1	UNLOADING	2213.186	2223.561
230	f1	1	TRANSPORTING	2223.561	2234.024
231	f1	1	IDLE	2234.024	2267.113
232	f1	1	LOADING	2267.113	2277.446
233	f1	1	BUSY	2277.446	2287.889
234	f1	1	UNLOADING	2287.889	2298.394
235	f1	1	TRANSPORTING	2298.394	2309.393
236	f1	1	IDLE	2309.393	4394.907
237	g1	1	IDLE	0	390.212
238	g1	1	SETUP	390.212	402.704
239	g1	1	LOADING	402.704	412.911
240	g1	1	BUSY	412.911	469.741
241	g1	1	UNLOADING	469.741	480.709
242	g1	1	TRANSPORTING	480.709	490.715
243	g1	1	LOADING	490.715	501.679
244	g1	1	BUSY	501.679	561.848
245	g1	1	UNLOADING	561.848	572.795
246	g1	1	TRANSPORTING	572.795	583.732
247	g1	1	IDLE	583.732	689.45
248	g1	1	LOADING	689.45	699.847
249	g1	1	BUSY	699.847	756.759
250	g1	1	UNLOADING	756.759	767.053
251	g1	1	TRANSPORTING	767.053	777.559
252	g1	1	LOADING	777.559	787.675
253	g1	1	BUSY	787.675	846.913
254	g1	1	UNLOADING	846.913	857.573
255	g1	1	TRANSPORTING	857.573	867.73
256	g1	1	IDLE	867.73	967.492
257	g1	1	SETUP	967.492	977.632
258	g1	1	LOADING	977.632	988.327
259	g1	1	BUSY	988.327	999.132
260	g1	1	UNLOADING	999.132	1009.137
261	g1	1	TRANSPORTING	1009.137	1019.66
262	g1	1	LOADING	1019.66	1030.404
263	g1	1	BUSY	1030.404	1040.546
264	g1	1	UNLOADING	1040.546	1051.028
265	g1	1	TRANSPORTING	1051.028	1061.573
266	g1	1	IDLE	1061.573	1298.944
267	g1	1	LOADING	1298.944	1309.521
268	g1	1	BUSY	1309.521	1319.726
269	g1	1	UNLOADING	1319.726	1330.349
270	g1	1	TRANSPORTING	1330.349	1340.534
271	g1	1	LOADING	1340.534	1350.545
272	g1	1	BUSY	1350.545	1360.706
273	g1	1	UNLOADING	1360.706	1370.884
274	g1	1	TRANSPORTING	1370.884	1381.424
275	g1	1	IDLE	1381.424	1673.184
276	g1	1	SETUP	1673.184	1683.43
277	g1	1	LOADING	1683.43	1693.824
278	g1	1	BUSY	1693.824	1750.021
279	g1	1	UNLOADING	1750.021	1760.453
280	g1	1	TRANSPORTING	1760.453	1770.686
281	g1	1	LOADING	1770.686	1781.576
282	g1	1	BUSY	1781.576	1836.787
283	g1	1	UNLOADING	1836.787	1847.379
284	g1	1	TRANSPORTING	1847.379	1858.034
285	g1	1	IDLE	1858.034	2181.342
286	g1	1	SETUP	2181.342	2191.995
287	g1	1	LOADING	2191.995	2202.979
288	g1	1	BUSY	2202.979	2213.186
289	g1	1	UNLOADING	2213.186	2223.561
290	g1	1	TRANSPORTING	2223.561	2234.024
291	g1	1	IDLE	2234.024	2267.113
292	g1	1	LOADING	2267.113	2277.446
293	g1	1	BUSY	2277.446	2287.889
294	g1	1	UNLOADING	2287.889	2298.394
295	g1	1	TRANSPORTING	2298.394	2309.393
296	g1	1	IDLE	2309.393	4394.907
297	a2	1	IDLE	0	1019.66
298	a2	1	LOADING	1019.66	1041.122
299	a2	1	BUSY	1041.122	1275.349
300	a2	1	UNLOADING	1275.349	1319.108
301	a2	1	TRANSPORTING	1319.108	1321.167
302	a2	1	IDLE	1321.167	1340.534
303	a2	1	LOADING	1340.534	1360.848
304	a2	1	BUSY	1360.848	1594.357
305	a2	1	UNLOADING	1594.357	1637.333
306	a2	1	TRANSPORTING	1637.333	1639.374
307	a2	1	IDLE	1639.374	1771.375
308	a2	1	LOADING	1771.375	1791.731
309	a2	1	BUSY	1791.731	2071.564
310	a2	1	UNLOADING	2071.564	2112.496
311	a2	1	TRANSPORTING	2112.496	2114.52
312	a2	1	IDLE	2114.52	2234.024
313	a2	1	LOADING	2234.024	2254.951
314	a2	1	BUSY	2254.951	2487.457
315	a2	1	UNLOADING	2487.457	2529.487
316	a2	1	TRANSPORTING	2529.487	2531.68
317	a2	1	LOADING	2531.68	2552.856
318	a2	1	BUSY	2552.856	2825.68
319	a2	1	UNLOADING	2825.68	2869.613
320	a2	1	TRANSPORTING	2869.613	2871.614
321	a2	1	IDLE	2871.614	2975.359
322	a2	1	LOADING	2975.359	2996.805
323	a2	1	BUSY	2996.805	3276.977
324	a2	1	UNLOADING	3276.977	3319.444
325	a2	1	TRANSPORTING	3319.444	3321.563
326	a2	1	IDLE	3321.563	3430.712
327	a2	1	LOADING	3430.712	3451.92
328	a2	1	BUSY	3451.92	3715.943
329	a2	1	UNLOADING	3715.943	3757.636
330	a2	1	TRANSPORTING	3757.636	3759.644
331	a2	1	IDLE	3759.644	3889.251
332	a2	1	LOADING	3889.251	3910.779
333	a2	1	BUSY	3910.779	4191.258
334	a2	1	UNLOADING	4191.258	4234.887
335	a2	1	TRANSPORTING	4234.887	4237.008
336	a2	1	IDLE	4237.008	4394.907
337	b2	1	IDLE	0	1061.573
338	b2	1	LOADING	1061.573	1083.034
339	b2	1	BUSY	1083.034	1317.261
340	b2	1	UNLOADING	1317.261	1361.021
341	b2	1	TRANSPORTING	1361.021	1363.08
342	b2	1	IDLE	1363.08	1381.424
343	b2	1	LOADING	1381.424	1401.738
344	b2	1	BUSY	1401.738	1635.247
345	b2	1	UNLOADING	1635.247	1678.223
346	b2	1	TRANSPORTING	1678.223	1680.264
347	b2	1	IDLE	1680.264	2060.961
348	b2	1	LOADING	2060.961	2081.317
349	b2	1	BUSY	2081.317	2361.15
350	b2	1	UNLOADING	2361.15	2402.083
351	b2	1	TRANSPORTING	2402.083	2404.107
352	b2	1	LOADING	2404.107	2425.033
353	b2	1	BUSY	2425.033	2657.54
354	b2	1	UNLOADING	2657.54	2699.57
355	b2	1	TRANSPORTING	2699.57	2701.763
356	b2	1	IDLE	2701.763	4394.907
357	c2	1	IDLE	0	1321.167
358	c2	1	LOADING	1321.167	1337.264
359	c2	1	BUSY	1337.264	1368.494
360	c2	1	UNLOADING	1368.494	1383.805
361	c2	1	TRANSPORTING	1383.805	1385.872
362	c2	1	IDLE	1385.872	1639.374
363	c2	1	LOADING	1639.374	1655.826
364	c2	1	BUSY	1655.826	1685.844
365	c2	1	UNLOADING	1685.844	1702.29
366	c2	1	TRANSPORTING	1702.29	1704.478
367	c2	1	LOADING	1704.478	1720.898
368	c2	1	BUSY	1720.898	1753.71
369	c2	1	UNLOADING	1753.71	1769.305
370	c2	1	TRANSPORTING	1769.305	1771.375
371	c2	1	IDLE	1771.375	1996.673
372	c2	1	LOADING	1996.673	2012.114
373	c2	1	BUSY	2012.114	2043.633
374	c2	1	UNLOADING	2043.633	2058.807
375	c2	1	TRANSPORTING	2058.807	2060.961
376	c2	1	IDLE	2060.961	2454.401
377	c2	1	LOADING	2454.401	2470.391
378	c2	1	BUSY	2470.391	2500.861
379	c2	1	UNLOADING	2500.861	2516.428
380	c2	1	TRANSPORTING	2516.428	2518.456
381	c2	1	IDLE	2518.456	2531.68
382	c2	1	LOADING	2531.68	2547.722
383	c2	1	BUSY	2547.722	2580.138
384	c2	1	UNLOADING	2580.138	2595.146
385	c2	1	TRANSPORTING	2595.146	2597.25
386	c2	1	IDLE	2597.25	2701.763
387	c2	1	LOADING	2701.763	2717.879
388	c2	1	BUSY	2717.879	2748.305
389	c2	1	UNLOADING	2748.305	2764.027
390	c2	1	TRANSPORTING	2764.027	2766.136
391	c2	1	IDLE	2766.136	2910.906
392	c2	1	LOADING	2910.906	2926.772
393	c2	1	BUSY	2926.772	2957.387
394	c2	1	UNLOADING	2957.387	2973.322
395	c2	1	TRANSPORTING	2973.322	2975.359
396	c2	1	IDLE	2975.359	3367.838
397	c2	1	LOADING	3367.838	3382.854
398	c2	1	BUSY	3382.854	3413.337
399	c2	1	UNLOADING	3413.337	3428.604
400	c2	1	TRANSPORTING	3428.604	3430.712
401	c2	1	IDLE	3430.712	3824.419
402	c2	1	LOADING	3824.419	3840.879
403	c2	1	BUSY	3840.879	3871.616
404	c2	1	UNLOADING	3871.616	3887.208
405	c2	1	TRANSPORTING	3887.208	3889.251
406	c2	1	IDLE	3889.251	4394.907
407	d2	1	IDLE	0	1363.08
408	d2	1	LOADING	1363.08	1379.176
409	d2	1	BUSY	1379.176	1410.406
410	d2	1	UNLOADING	1410.406	1425.718
411	d2	1	TRANSPORTING	1425.718	1427.784
412	d2	1	IDLE	1427.784	1680.264
413	d2	1	LOADING	1680.264	1696.716
414	d2	1	BUSY	1696.716	1726.734
415	d2	1	UNLOADING	1726.734	1743.18
416	d2	1	TRANSPORTING	1743.18	1745.368
417	d2	1	IDLE	1745.368	4394.907
418	e2	1	IDLE	0	1385.872
419	e2	1	SETUP	1385.872	1398.364
420	e2	1	LOADING	1398.364	1408.572
421	e2	1	BUSY	1408.572	1465.402
422	e2	1	UNLOADING	1465.402	1476.369
423	e2	1	TRANSPORTING	1476.369	1486.376
424	e2	1	SETUP	1486.376	1498.868
425	e2	1	LOADING	1498.868	1509.807
426	e2	1	BUSY	1509.807	1570.017
427	e2	1	UNLOADING	1570.017	1580.954
428	e2	1	TRANSPORTING	1580.954	1591.351
429	e2	1	SETUP	1591.351	1603.843
430	e2	1	LOADING	1603.843	1614.137
431	e2	1	BUSY	1614.137	1671.923
432	e2	1	UNLOADING	1671.923	1682.039
433	e2	1	TRANSPORTING	1682.039	1692.81
434	e2	1	SETUP	1692.81	1705.302
435	e2	1	LOADING	1705.302	1715.458
436	e2	1	BUSY	1715.458	1772.539
437	e2	1	UNLOADING	1772.539	1782.678
438	e2	1	TRANSPORTING	1782.678	1793.373
439	e2	1	SETUP	1793.373	1805.865
440	e2	1	LOADING	1805.865	1815.87
441	e2	1	BUSY	1815.87	1873.748
442	e2	1	UNLOADING	1873.748	1884.492
443	e2	1	TRANSPORTING	1884.492	1894.634
444	e2	1	SETUP	1894.634	1907.126
445	e2	1	LOADING	1907.126	1917.67
446	e2	1	BUSY	1917.67	1975.844
447	e2	1	UNLOADING	1975.844	1986.049
448	e2	1	TRANSPORTING	1986.049	1996.673
449	e2	1	SETUP	1996.673	2009.165
450	e2	1	LOADING	2009.165	2019.175
451	e2	1	BUSY	2019.175	2075.061
452	e2	1	UNLOADING	2075.061	2085.239
453	e2	1	TRANSPORTING	2085.239	2095.78
454	e2	1	SETUP	2095.78	2108.272
455	e2	1	LOADING	2108.272	2118.517
456	e2	1	BUSY	2118.517	2175.687
457	e2	1	UNLOADING	2175.687	2185.905
458	e2	1	TRANSPORTING	2185.905	2196.337
459	e2	1	SETUP	2196.337	2207.227
460	e2	1	LOADING	2207.227	2217.265
461	e2	1	BUSY	2217.265	2227.857
462	e2	1	UNLOADING	2227.857	2238.512
463	e2	1	TRANSPORTING	2238.512	2248.632
464	e2	1	SETUP	2248.632	2259.522
465	e2	1	LOADING	2259.522	2270.506
466	e2	1	BUSY	2270.506	2280.713
467	e2	1	UNLOADING	2280.713	2291.088
468	e2	1	TRANSPORTING	2291.088	2301.551
469	e2	1	SETUP	2301.551	2312.441
470	e2	1	LOADING	2312.441	2322.884
471	e2	1	BUSY	2322.884	2333.388
472	e2	1	UNLOADING	2333.388	2344.387
473	e2	1	TRANSPORTING	2344.387	2355.018
474	e2	1	SETUP	2355.018	2365.526
475	e2	1	LOADING	2365.526	2376.017
476	e2	1	BUSY	2376.017	2433.375
477	e2	1	UNLOADING	2433.375	2443.683
478	e2	1	TRANSPORTING	2443.683	2454.401
479	e2	1	SETUP	2454.401	2464.61
480	e2	1	LOADING	2464.61	2474.783
481	e2	1	BUSY	2474.783	2485.332
482	e2	1	UNLOADING	2485.332	2495.887
483	e2	1	TRANSPORTING	2495.887	2506.475
484	e2	1	SETUP	2506.475	2516.685
485	e2	1	LOADING	2516.685	2527.384
486	e2	1	BUSY	2527.384	2537.588
487	e2	1	UNLOADING	2537.588	2547.843
488	e2	1	TRANSPORTING	2547.843	2558.621
489	e2	1	SETUP	2558.621	2568.831
490	e2	1	LOADING	2568.831	2579.814
491	e2	1	BUSY	2579.814	2590.617
492	e2	1	UNLOADING	2590.617	2601.454
493	e2	1	TRANSPORTING	2601.454	2611.617
494	e2	1	SETUP	2611.617	2621.625
495	e2	1	LOADING	2621.625	2632.257
496	e2	1	BUSY	2632.257	2688.401
497	e2	1	UNLOADING	2688.401	2699.281
498	e2	1	TRANSPORTING	2699.281	2709.988
499	e2	1	SETUP	2709.988	2719.997
500	e2	1	LOADING	2719.997	2730.506
501	e2	1	BUSY	2730.506	2790.935
502	e2	1	UNLOADING	2790.935	2801.088
503	e2	1	TRANSPORTING	2801.088	2811.799
504	e2	1	SETUP	2811.799	2821.808
505	e2	1	LOADING	2821.808	2831.931
506	e2	1	BUSY	2831.931	2890.325
507	e2	1	UNLOADING	2890.325	2900.807
508	e2	1	TRANSPORTING	2900.807	2910.906
509	e2	1	SETUP	2910.906	2920.934
510	e2	1	LOADING	2920.934	2931.526
511	e2	1	BUSY	2931.526	2941.599
512	e2	1	UNLOADING	2941.599	2951.673
513	e2	1	TRANSPORTING	2951.673	2962.353
514	e2	1	SETUP	2962.353	2972.381
515	e2	1	LOADING	2972.381	2982.985
516	e2	1	BUSY	2982.985	2993.835
517	e2	1	UNLOADING	2993.835	3004.188
518	e2	1	TRANSPORTING	3004.188	3014.787
519	e2	1	SETUP	3014.787	3024.815
520	e2	1	LOADING	3024.815	3035.692
521	e2	1	BUSY	3035.692	3046.436
522	e2	1	UNLOADING	3046.436	3056.859
523	e2	1	TRANSPORTING	3056.859	3067.235
524	e2	1	SETUP	3067.235	3077.965
525	e2	1	LOADING	3077.965	3088.852
526	e2	1	BUSY	3088.852	3144.092
527	e2	1	UNLOADING	3144.092	3154.55
528	e2	1	TRANSPORTING	3154.55	3165.412
529	e2	1	SETUP	3165.412	3176.142
530	e2	1	LOADING	3176.142	3186.204
531	e2	1	BUSY	3186.204	3245.405
532	e2	1	UNLOADING	3245.405	3255.833
533	e2	1	TRANSPORTING	3255.833	3266.832
534	e2	1	SETUP	3266.832	3277.562
535	e2	1	LOADING	3277.562	3288.148
536	e2	1	BUSY	3288.148	3346.268
537	e2	1	UNLOADING	3346.268	3356.931
538	e2	1	TRANSPORTING	3356.931	3367.838
539	e2	1	SETUP	3367.838	3378.086
540	e2	1	LOADING	3378.086	3388.793
541	e2	1	BUSY	3388.793	3399.131
542	e2	1	UNLOADING	3399.131	3409.738
543	e2	1	TRANSPORTING	3409.738	3420.054
544	e2	1	SETUP	3420.054	3430.302
545	e2	1	LOADING	3430.302	3440.753
546	e2	1	BUSY	3440.753	3451.122
547	e2	1	UNLOADING	3451.122	3461.586
548	e2	1	TRANSPORTING	3461.586	3471.763
549	e2	1	SETUP	3471.763	3482.012
550	e2	1	LOADING	3482.012	3492.727
551	e2	1	BUSY	3492.727	3503.471
552	e2	1	UNLOADING	3503.471	3514.4
553	e2	1	TRANSPORTING	3514.4	3524.99
554	e2	1	SETUP	3524.99	3535.1
555	e2	1	LOADING	3535.1	3545.875
556	e2	1	BUSY	3545.875	3602.561
557	e2	1	UNLOADING	3602.561	3613.441
558	e2	1	TRANSPORTING	3613.441	3624.072
559	e2	1	SETUP	3624.072	3634.182
560	e2	1	LOADING	3634.182	3644.379
561	e2	1	BUSY	3644.379	3703.529
562	e2	1	UNLOADING	3703.529	3713.687
563	e2	1	TRANSPORTING	3713.687	3723.729
564	e2	1	SETUP	3723.729	3733.84
565	e2	1	LOADING	3733.84	3744.626
566	e2	1	BUSY	3744.626	3803.546
567	e2	1	UNLOADING	3803.546	3813.657
568	e2	1	TRANSPORTING	3813.657	3824.419
569	e2	1	SETUP	3824.419	3834.735
570	e2	1	LOADING	3834.735	3845.402
571	e2	1	BUSY	3845.402	3855.829
572	e2	1	UNLOADING	3855.829	3866.229
573	e2	1	TRANSPORTING	3866.229	3876.973
574	e2	1	SETUP	3876.973	3887.29
575	e2	1	LOADING	3887.29	3898.054
576	e2	1	BUSY	3898.054	3908.376
577	e2	1	UNLOADING	3908.376	3918.889
578	e2	1	TRANSPORTING	3918.889	3929.368
579	e2	1	SETUP	3929.368	3939.684
580	e2	1	LOADING	3939.684	3949.716
581	e2	1	BUSY	3949.716	3960.16
582	e2	1	UNLOADING	3960.16	3970.852
583	e2	1	TRANSPORTING	3970.852	3981.571
584	e2	1	IDLE	3981.571	4237.008
585	e2	1	SETUP	4237.008	4247.325
586	e2	1	LOADING	4247.325	4257.613
587	e2	1	BUSY	4257.613	4268.395
588	e2	1	UNLOADING	4268.395	4279.361
589	e2	1	TRANSPORTING	4279.361	4290.357
590	e2	1	SETUP	4290.357	4300.674
591	e2	1	LOADING	4300.674	4311.119
592	e2	1	BUSY	4311.119	4321.249
593	e2	1	UNLOADING	4321.249	4331.484
594	e2	1	TRANSPORTING	4331.484	4342.14
595	e2	1	SETUP	4342.14	4352.457
596	e2	1	LOADING	4352.457	4363.012
597	e2	1	BUSY	4363.012	4373.263
598	e2	1	UNLOADING	4373.263	4384.183
599	e2	1	TRANSPORTING	4384.183	4394.907
600	a1	2	IDLE	0	24
601	a1	2	LOADING	24	45.462
602	a1	2	BUSY	45.462	279.689
603	a1	2	UNLOADING	279.689	323.448
604	a1	2	TRANSPORTING	323.448	325.507
605	a1	2	IDLE	325.507	555.819
606	a1	2	LOADING	555.819	576.132
607	a1	2	BUSY	576.132	834.696
608	a1	2	UNLOADING	834.696	877.672
609	a1	2	TRANSPORTING	877.672	879.713
610	a1	2	IDLE	879.713	2453.317
611	b1	2	IDLE	0	60
612	b1	2	LOADING	60	81.462
613	b1	2	BUSY	81.462	315.689
614	b1	2	UNLOADING	315.689	359.448
615	b1	2	TRANSPORTING	359.448	361.507
616	b1	2	IDLE	361.507	650.63
617	b1	2	LOADING	650.63	670.943
618	b1	2	BUSY	670.943	929.507
619	b1	2	UNLOADING	929.507	972.483
620	b1	2	TRANSPORTING	972.483	974.524
621	b1	2	IDLE	974.524	2453.317
622	c1	2	IDLE	0	325.507
623	c1	2	LOADING	325.507	341.603
624	c1	2	BUSY	341.603	372.833
625	c1	2	UNLOADING	372.833	388.145
626	c1	2	TRANSPORTING	388.145	390.212
627	c1	2	IDLE	390.212	490.715
628	c1	2	LOADING	490.715	507.167
629	c1	2	BUSY	507.167	537.185
630	c1	2	UNLOADING	537.185	553.631
631	c1	2	TRANSPORTING	553.631	555.819
632	c1	2	IDLE	555.819	583.732
633	c1	2	LOADING	583.732	600.153
634	c1	2	BUSY	600.153	632.964
635	c1	2	UNLOADING	632.964	648.56
636	c1	2	TRANSPORTING	648.56	650.63
637	c1	2	IDLE	650.63	2453.317
638	d1	2	IDLE	0	361.507
639	d1	2	LOADING	361.507	377.603
640	d1	2	BUSY	377.603	408.833
641	d1	2	UNLOADING	408.833	424.145
642	d1	2	TRANSPORTING	424.145	426.212
643	d1	2	IDLE	426.212	2453.317
644	e1	2	IDLE	0	390.212
645	e1	2	SETUP	390.212	402.704
646	e1	2	LOADING	402.704	412.911
647	e1	2	BUSY	412.911	469.741
648	e1	2	UNLOADING	469.741	480.709
649	e1	2	TRANSPORTING	480.709	490.715
650	e1	2	LOADING	490.715	501.679
651	e1	2	BUSY	501.679	561.848
652	e1	2	UNLOADING	561.848	572.795
653	e1	2	TRANSPORTING	572.795	583.732
654	e1	2	IDLE	583.732	879.713
655	e1	2	SETUP	879.713	890.061
656	e1	2	LOADING	890.061	900.355
657	e1	2	BUSY	900.355	910.861
658	e1	2	UNLOADING	910.861	920.977
659	e1	2	TRANSPORTING	920.977	931.748
660	e1	2	IDLE	931.748	974.524
661	e1	2	LOADING	974.524	985.184
662	e1	2	BUSY	985.184	995.341
663	e1	2	UNLOADING	995.341	1005.719
664	e1	2	TRANSPORTING	1005.719	1015.859
665	e1	2	IDLE	1015.859	2453.317
666	f1	2	IDLE	0	390.212
667	f1	2	SETUP	390.212	402.704
668	f1	2	LOADING	402.704	412.911
669	f1	2	BUSY	412.911	469.741
670	f1	2	UNLOADING	469.741	480.709
671	f1	2	TRANSPORTING	480.709	490.715
672	f1	2	LOADING	490.715	501.679
673	f1	2	BUSY	501.679	561.848
674	f1	2	UNLOADING	561.848	572.795
675	f1	2	TRANSPORTING	572.795	583.732
676	f1	2	IDLE	583.732	879.713
677	f1	2	SETUP	879.713	890.061
678	f1	2	LOADING	890.061	900.355
679	f1	2	BUSY	900.355	910.861
680	f1	2	UNLOADING	910.861	920.977
681	f1	2	TRANSPORTING	920.977	931.748
682	f1	2	IDLE	931.748	974.524
683	f1	2	LOADING	974.524	985.184
684	f1	2	BUSY	985.184	995.341
685	f1	2	UNLOADING	995.341	1005.719
686	f1	2	TRANSPORTING	1005.719	1015.859
687	f1	2	IDLE	1015.859	2453.317
688	g1	2	IDLE	0	390.212
689	g1	2	SETUP	390.212	402.704
690	g1	2	LOADING	402.704	412.911
691	g1	2	BUSY	412.911	469.741
692	g1	2	UNLOADING	469.741	480.709
693	g1	2	TRANSPORTING	480.709	490.715
694	g1	2	LOADING	490.715	501.679
695	g1	2	BUSY	501.679	561.848
696	g1	2	UNLOADING	561.848	572.795
697	g1	2	TRANSPORTING	572.795	583.732
698	g1	2	IDLE	583.732	879.713
699	g1	2	SETUP	879.713	890.061
700	g1	2	LOADING	890.061	900.355
701	g1	2	BUSY	900.355	910.861
702	g1	2	UNLOADING	910.861	920.977
703	g1	2	TRANSPORTING	920.977	931.748
704	g1	2	IDLE	931.748	974.524
705	g1	2	LOADING	974.524	985.184
706	g1	2	BUSY	985.184	995.341
707	g1	2	UNLOADING	995.341	1005.719
708	g1	2	TRANSPORTING	1005.719	1015.859
709	g1	2	IDLE	1015.859	2453.317
710	a2	2	IDLE	0	931.748
711	a2	2	LOADING	931.748	953.209
712	a2	2	BUSY	953.209	1187.436
713	a2	2	UNLOADING	1187.436	1231.196
714	a2	2	TRANSPORTING	1231.196	1233.254
715	a2	2	IDLE	1233.254	1671.794
716	a2	2	LOADING	1671.794	1692.108
717	a2	2	BUSY	1692.108	1950.672
718	a2	2	UNLOADING	1950.672	1993.648
719	a2	2	TRANSPORTING	1993.648	1995.689
720	a2	2	IDLE	1995.689	2453.317
721	b2	2	IDLE	0	1015.859
722	b2	2	LOADING	1015.859	1037.32
723	b2	2	BUSY	1037.32	1271.547
724	b2	2	UNLOADING	1271.547	1315.307
725	b2	2	TRANSPORTING	1315.307	1317.366
726	b2	2	IDLE	1317.366	1973.048
727	b2	2	LOADING	1973.048	1993.362
728	b2	2	BUSY	1993.362	2251.926
729	b2	2	UNLOADING	2251.926	2294.902
730	b2	2	TRANSPORTING	2294.902	2296.943
731	b2	2	IDLE	2296.943	2453.317
732	c2	2	IDLE	0	1233.254
733	c2	2	LOADING	1233.254	1249.351
734	c2	2	BUSY	1249.351	1280.581
735	c2	2	UNLOADING	1280.581	1295.893
736	c2	2	TRANSPORTING	1295.893	1297.959
737	c2	2	IDLE	1297.959	1317.366
738	c2	2	LOADING	1317.366	1333.817
739	c2	2	BUSY	1333.817	1363.835
740	c2	2	UNLOADING	1363.835	1380.281
741	c2	2	TRANSPORTING	1380.281	1382.469
742	c2	2	IDLE	1382.469	1604.897
743	c2	2	LOADING	1604.897	1621.318
744	c2	2	BUSY	1621.318	1654.129
745	c2	2	UNLOADING	1654.129	1669.725
746	c2	2	TRANSPORTING	1669.725	1671.794
747	c2	2	IDLE	1671.794	1908.76
748	c2	2	LOADING	1908.76	1924.201
749	c2	2	BUSY	1924.201	1955.72
750	c2	2	UNLOADING	1955.72	1970.894
751	c2	2	TRANSPORTING	1970.894	1973.048
752	c2	2	IDLE	1973.048	2453.317
753	d2	2	IDLE	0	2453.317
754	e2	2	IDLE	0	1297.959
755	e2	2	SETUP	1297.959	1310.451
756	e2	2	LOADING	1310.451	1320.659
757	e2	2	BUSY	1320.659	1377.489
758	e2	2	UNLOADING	1377.489	1388.457
759	e2	2	TRANSPORTING	1388.457	1398.463
760	e2	2	SETUP	1398.463	1410.955
761	e2	2	LOADING	1410.955	1421.895
762	e2	2	BUSY	1421.895	1482.104
763	e2	2	UNLOADING	1482.104	1493.041
764	e2	2	TRANSPORTING	1493.041	1503.439
765	e2	2	SETUP	1503.439	1515.931
766	e2	2	LOADING	1515.931	1526.225
767	e2	2	BUSY	1526.225	1584.01
768	e2	2	UNLOADING	1584.01	1594.126
769	e2	2	TRANSPORTING	1594.126	1604.897
770	e2	2	SETUP	1604.897	1617.389
771	e2	2	LOADING	1617.389	1627.546
772	e2	2	BUSY	1627.546	1684.626
773	e2	2	UNLOADING	1684.626	1694.766
774	e2	2	TRANSPORTING	1694.766	1705.461
775	e2	2	SETUP	1705.461	1717.953
776	e2	2	LOADING	1717.953	1727.958
777	e2	2	BUSY	1727.958	1785.835
778	e2	2	UNLOADING	1785.835	1796.579
779	e2	2	TRANSPORTING	1796.579	1806.721
780	e2	2	SETUP	1806.721	1819.213
781	e2	2	LOADING	1819.213	1829.758
782	e2	2	BUSY	1829.758	1887.932
783	e2	2	UNLOADING	1887.932	1898.137
784	e2	2	TRANSPORTING	1898.137	1908.76
785	e2	2	IDLE	1908.76	1995.689
786	e2	2	SETUP	1995.689	2005.699
787	e2	2	LOADING	2005.699	2015.86
788	e2	2	BUSY	2015.86	2026.038
789	e2	2	UNLOADING	2026.038	2036.579
790	e2	2	TRANSPORTING	2036.579	2047.553
791	e2	2	SETUP	2047.553	2057.563
792	e2	2	LOADING	2057.563	2067.958
793	e2	2	BUSY	2067.958	2078.175
794	e2	2	UNLOADING	2078.175	2088.607
795	e2	2	TRANSPORTING	2088.607	2098.841
796	e2	2	SETUP	2098.841	2108.851
797	e2	2	LOADING	2108.851	2118.89
798	e2	2	BUSY	2118.89	2129.482
799	e2	2	UNLOADING	2129.482	2140.137
800	e2	2	TRANSPORTING	2140.137	2150.257
801	e2	2	IDLE	2150.257	2296.943
802	e2	2	SETUP	2296.943	2306.954
803	e2	2	LOADING	2306.954	2317.938
804	e2	2	BUSY	2317.938	2328.145
805	e2	2	UNLOADING	2328.145	2338.519
806	e2	2	TRANSPORTING	2338.519	2348.983
807	e2	2	SETUP	2348.983	2358.993
808	e2	2	LOADING	2358.993	2369.436
809	e2	2	BUSY	2369.436	2379.941
810	e2	2	UNLOADING	2379.941	2390.94
811	e2	2	TRANSPORTING	2390.94	2401.57
812	e2	2	SETUP	2401.57	2411.581
813	e2	2	LOADING	2411.581	2422.088
814	e2	2	BUSY	2422.088	2432.58
815	e2	2	UNLOADING	2432.58	2443.009
816	e2	2	TRANSPORTING	2443.009	2453.317
817	a1	3	IDLE	0	12
818	a1	3	LOADING	12	33.462
819	a1	3	BUSY	33.462	267.689
820	a1	3	UNLOADING	267.689	311.448
821	a1	3	TRANSPORTING	311.448	313.507
822	a1	3	LOADING	313.507	333.82
823	a1	3	BUSY	333.82	567.33
824	a1	3	UNLOADING	567.33	610.306
825	a1	3	TRANSPORTING	610.306	612.347
826	a1	3	LOADING	612.347	632.703
827	a1	3	BUSY	632.703	912.536
828	a1	3	UNLOADING	912.536	953.468
829	a1	3	TRANSPORTING	953.468	955.492
830	a1	3	LOADING	955.492	976.419
831	a1	3	BUSY	976.419	1242.721
832	a1	3	UNLOADING	1242.721	1284.752
833	a1	3	TRANSPORTING	1284.752	1286.944
834	a1	3	IDLE	1286.944	3387.503
835	b1	3	IDLE	0	36
836	b1	3	LOADING	36	57.462
837	b1	3	BUSY	57.462	291.689
838	b1	3	UNLOADING	291.689	335.448
839	b1	3	TRANSPORTING	335.448	337.507
840	b1	3	LOADING	337.507	357.82
841	b1	3	BUSY	357.82	591.33
842	b1	3	UNLOADING	591.33	634.306
843	b1	3	TRANSPORTING	634.306	636.347
844	b1	3	IDLE	636.347	638.63
845	b1	3	LOADING	638.63	658.986
846	b1	3	BUSY	658.986	938.819
847	b1	3	UNLOADING	938.819	979.751
848	b1	3	TRANSPORTING	979.751	981.775
849	b1	3	LOADING	981.775	1002.702
850	b1	3	BUSY	1002.702	1269.004
851	b1	3	UNLOADING	1269.004	1311.034
852	b1	3	TRANSPORTING	1311.034	1313.227
853	b1	3	IDLE	1313.227	3387.503
854	c1	3	IDLE	0	313.507
855	c1	3	LOADING	313.507	329.603
856	c1	3	BUSY	329.603	360.833
857	c1	3	UNLOADING	360.833	376.145
858	c1	3	TRANSPORTING	376.145	378.212
859	c1	3	IDLE	378.212	478.715
860	c1	3	LOADING	478.715	495.167
861	c1	3	BUSY	495.167	525.185
862	c1	3	UNLOADING	525.185	541.631
863	c1	3	TRANSPORTING	541.631	543.819
864	c1	3	IDLE	543.819	571.732
865	c1	3	LOADING	571.732	588.153
866	c1	3	BUSY	588.153	620.964
867	c1	3	UNLOADING	620.964	636.56
868	c1	3	TRANSPORTING	636.56	638.63
869	c1	3	LOADING	638.63	654.071
870	c1	3	BUSY	654.071	685.59
871	c1	3	UNLOADING	685.59	700.764
872	c1	3	TRANSPORTING	700.764	702.918
873	c1	3	IDLE	702.918	765.559
874	c1	3	LOADING	765.559	781.549
875	c1	3	BUSY	781.549	812.019
876	c1	3	UNLOADING	812.019	827.587
877	c1	3	TRANSPORTING	827.587	829.615
878	c1	3	IDLE	829.615	857.985
879	c1	3	LOADING	857.985	874.027
880	c1	3	BUSY	874.027	906.443
881	c1	3	UNLOADING	906.443	921.45
882	c1	3	TRANSPORTING	921.45	923.555
883	c1	3	IDLE	923.555	3387.503
884	d1	3	IDLE	0	337.507
885	d1	3	LOADING	337.507	353.603
886	d1	3	BUSY	353.603	384.833
887	d1	3	UNLOADING	384.833	400.145
888	d1	3	TRANSPORTING	400.145	402.212
889	d1	3	IDLE	402.212	612.347
890	d1	3	LOADING	612.347	628.798
891	d1	3	BUSY	628.798	658.817
892	d1	3	UNLOADING	658.817	675.262
893	d1	3	TRANSPORTING	675.262	677.45
894	d1	3	IDLE	677.45	3387.503
895	e1	3	IDLE	0	378.212
896	e1	3	SETUP	378.212	390.704
897	e1	3	LOADING	390.704	400.911
898	e1	3	BUSY	400.911	457.741
899	e1	3	UNLOADING	457.741	468.709
900	e1	3	TRANSPORTING	468.709	478.715
901	e1	3	LOADING	478.715	489.679
902	e1	3	BUSY	489.679	549.848
903	e1	3	UNLOADING	549.848	560.795
904	e1	3	TRANSPORTING	560.795	571.732
905	e1	3	IDLE	571.732	677.45
906	e1	3	LOADING	677.45	687.847
907	e1	3	BUSY	687.847	744.759
908	e1	3	UNLOADING	744.759	755.053
909	e1	3	TRANSPORTING	755.053	765.559
910	e1	3	LOADING	765.559	775.675
911	e1	3	BUSY	775.675	834.913
912	e1	3	UNLOADING	834.913	845.573
913	e1	3	TRANSPORTING	845.573	855.73
914	e1	3	IDLE	855.73	955.492
915	e1	3	SETUP	955.492	965.632
916	e1	3	LOADING	965.632	976.327
917	e1	3	BUSY	976.327	987.132
918	e1	3	UNLOADING	987.132	997.137
919	e1	3	TRANSPORTING	997.137	1007.66
920	e1	3	LOADING	1007.66	1018.404
921	e1	3	BUSY	1018.404	1028.546
922	e1	3	UNLOADING	1028.546	1039.028
923	e1	3	TRANSPORTING	1039.028	1049.573
924	e1	3	IDLE	1049.573	1286.944
925	e1	3	LOADING	1286.944	1297.521
926	e1	3	BUSY	1297.521	1307.726
927	e1	3	UNLOADING	1307.726	1318.349
928	e1	3	TRANSPORTING	1318.349	1328.534
929	e1	3	LOADING	1328.534	1338.545
930	e1	3	BUSY	1338.545	1348.706
931	e1	3	UNLOADING	1348.706	1358.884
932	e1	3	TRANSPORTING	1358.884	1369.424
933	e1	3	IDLE	1369.424	3387.503
934	f1	3	IDLE	0	378.212
935	f1	3	SETUP	378.212	390.704
936	f1	3	LOADING	390.704	400.911
937	f1	3	BUSY	400.911	457.741
938	f1	3	UNLOADING	457.741	468.709
939	f1	3	TRANSPORTING	468.709	478.715
940	f1	3	LOADING	478.715	489.679
941	f1	3	BUSY	489.679	549.848
942	f1	3	UNLOADING	549.848	560.795
943	f1	3	TRANSPORTING	560.795	571.732
944	f1	3	IDLE	571.732	677.45
945	f1	3	LOADING	677.45	687.847
946	f1	3	BUSY	687.847	744.759
947	f1	3	UNLOADING	744.759	755.053
948	f1	3	TRANSPORTING	755.053	765.559
949	f1	3	SETUP	765.559	770.945
950	f1	3	LOADING	770.945	781.605
951	f1	3	BUSY	781.605	837.467
952	f1	3	UNLOADING	837.467	847.845
953	f1	3	TRANSPORTING	847.845	857.985
954	f1	3	IDLE	857.985	955.492
955	f1	3	SETUP	955.492	968.459
956	f1	3	LOADING	968.459	978.464
957	f1	3	BUSY	978.464	988.987
958	f1	3	UNLOADING	988.987	999.731
959	f1	3	TRANSPORTING	999.731	1009.873
960	f1	3	SETUP	1009.873	1015.145
961	f1	3	LOADING	1015.145	1025.722
962	f1	3	BUSY	1025.722	1035.927
963	f1	3	UNLOADING	1035.927	1046.55
964	f1	3	TRANSPORTING	1046.55	1056.735
965	f1	3	IDLE	1056.735	1286.944
966	f1	3	SETUP	1286.944	1292.025
967	f1	3	LOADING	1292.025	1302.203
968	f1	3	BUSY	1302.203	1312.743
969	f1	3	UNLOADING	1312.743	1323.717
970	f1	3	TRANSPORTING	1323.717	1333.962
971	f1	3	SETUP	1333.962	1339.071
972	f1	3	LOADING	1339.071	1349.503
973	f1	3	BUSY	1349.503	1359.736
974	f1	3	UNLOADING	1359.736	1370.626
975	f1	3	TRANSPORTING	1370.626	1380.664
976	f1	3	IDLE	1380.664	3387.503
977	g1	3	IDLE	0	378.212
978	g1	3	SETUP	378.212	390.704
979	g1	3	LOADING	390.704	400.911
980	g1	3	BUSY	400.911	457.741
981	g1	3	UNLOADING	457.741	468.709
982	g1	3	TRANSPORTING	468.709	478.715
983	g1	3	LOADING	478.715	489.679
984	g1	3	BUSY	489.679	549.848
985	g1	3	UNLOADING	549.848	560.795
986	g1	3	TRANSPORTING	560.795	571.732
987	g1	3	IDLE	571.732	677.45
988	g1	3	LOADING	677.45	687.847
989	g1	3	BUSY	687.847	744.759
990	g1	3	UNLOADING	744.759	755.053
991	g1	3	TRANSPORTING	755.053	765.559
992	g1	3	LOADING	765.559	775.675
993	g1	3	BUSY	775.675	834.913
994	g1	3	UNLOADING	834.913	845.573
995	g1	3	TRANSPORTING	845.573	855.73
996	g1	3	IDLE	855.73	955.492
997	g1	3	SETUP	955.492	965.632
998	g1	3	LOADING	965.632	976.327
999	g1	3	BUSY	976.327	987.132
1000	g1	3	UNLOADING	987.132	997.137
1001	g1	3	TRANSPORTING	997.137	1007.66
1002	g1	3	SETUP	1007.66	1012.731
1003	g1	3	LOADING	1012.731	1023.213
1004	g1	3	BUSY	1023.213	1033.758
1005	g1	3	UNLOADING	1033.758	1044.335
1006	g1	3	TRANSPORTING	1044.335	1054.54
1007	g1	3	IDLE	1054.54	1286.944
1008	g1	3	SETUP	1286.944	1292.036
1009	g1	3	LOADING	1292.036	1302.047
1010	g1	3	BUSY	1302.047	1312.208
1011	g1	3	UNLOADING	1312.208	1322.386
1012	g1	3	TRANSPORTING	1322.386	1332.927
1013	g1	3	LOADING	1332.927	1343.9
1014	g1	3	BUSY	1343.9	1354.146
1015	g1	3	UNLOADING	1354.146	1364.54
1016	g1	3	TRANSPORTING	1364.54	1374.758
1017	g1	3	IDLE	1374.758	3387.503
1018	a2	3	IDLE	0	1009.873
1019	a2	3	LOADING	1009.873	1031.334
1020	a2	3	BUSY	1031.334	1265.561
1021	a2	3	UNLOADING	1265.561	1309.321
1022	a2	3	TRANSPORTING	1309.321	1311.38
1023	a2	3	IDLE	1311.38	1333.962
1024	a2	3	LOADING	1333.962	1354.276
1025	a2	3	BUSY	1354.276	1587.785
1026	a2	3	UNLOADING	1587.785	1630.761
1027	a2	3	TRANSPORTING	1630.761	1632.802
1028	a2	3	IDLE	1632.802	1739.389
1029	a2	3	LOADING	1739.389	1759.745
1030	a2	3	BUSY	1759.745	2039.578
1031	a2	3	UNLOADING	2039.578	2080.51
1032	a2	3	TRANSPORTING	2080.51	2082.534
1033	a2	3	IDLE	2082.534	2457.954
1034	a2	3	LOADING	2457.954	2478.88
1035	a2	3	BUSY	2478.88	2745.182
1036	a2	3	UNLOADING	2745.182	2787.213
1037	a2	3	TRANSPORTING	2787.213	2789.405
1038	a2	3	IDLE	2789.405	2906.205
1039	a2	3	LOADING	2906.205	2927.38
1040	a2	3	BUSY	2927.38	3200.205
1041	a2	3	UNLOADING	3200.205	3244.137
1042	a2	3	TRANSPORTING	3244.137	3246.139
1043	a2	3	IDLE	3246.139	3387.503
1044	b2	3	IDLE	0	1056.735
1045	b2	3	LOADING	1056.735	1078.197
1046	b2	3	BUSY	1078.197	1312.424
1047	b2	3	UNLOADING	1312.424	1356.183
1048	b2	3	TRANSPORTING	1356.183	1358.242
1049	b2	3	IDLE	1358.242	1380.664
1050	b2	3	LOADING	1380.664	1400.978
1051	b2	3	BUSY	1400.978	1634.487
1052	b2	3	UNLOADING	1634.487	1677.463
1053	b2	3	TRANSPORTING	1677.463	1679.504
1054	b2	3	IDLE	1679.504	2018.715
1055	b2	3	LOADING	2018.715	2039.071
1056	b2	3	BUSY	2039.071	2318.904
1057	b2	3	UNLOADING	2318.904	2359.836
1058	b2	3	TRANSPORTING	2359.836	2361.86
1059	b2	3	IDLE	2361.86	3387.503
1060	c2	3	IDLE	0	1311.38
1061	c2	3	LOADING	1311.38	1327.476
1062	c2	3	BUSY	1327.476	1358.706
1063	c2	3	UNLOADING	1358.706	1374.018
1064	c2	3	TRANSPORTING	1374.018	1376.084
1065	c2	3	IDLE	1376.084	1632.802
1066	c2	3	LOADING	1632.802	1649.254
1067	c2	3	BUSY	1649.254	1679.272
1068	c2	3	UNLOADING	1679.272	1695.718
1069	c2	3	TRANSPORTING	1695.718	1697.906
1070	c2	3	LOADING	1697.906	1714.327
1071	c2	3	BUSY	1714.327	1747.138
1072	c2	3	UNLOADING	1747.138	1762.734
1073	c2	3	TRANSPORTING	1762.734	1764.803
1074	c2	3	IDLE	1764.803	1954.426
1075	c2	3	LOADING	1954.426	1969.867
1076	c2	3	BUSY	1969.867	2001.387
1077	c2	3	UNLOADING	2001.387	2016.561
1078	c2	3	TRANSPORTING	2016.561	2018.715
1079	c2	3	IDLE	2018.715	2393.898
1080	c2	3	LOADING	2393.898	2409.888
1081	c2	3	BUSY	2409.888	2440.358
1082	c2	3	UNLOADING	2440.358	2455.926
1083	c2	3	TRANSPORTING	2455.926	2457.954
1084	c2	3	IDLE	2457.954	2840.634
1085	c2	3	LOADING	2840.634	2856.677
1086	c2	3	BUSY	2856.677	2889.093
1087	c2	3	UNLOADING	2889.093	2904.1
1088	c2	3	TRANSPORTING	2904.1	2906.205
1089	c2	3	IDLE	2906.205	3387.503
1090	d2	3	IDLE	0	1358.242
1091	d2	3	LOADING	1358.242	1374.338
1092	d2	3	BUSY	1374.338	1405.568
1093	d2	3	UNLOADING	1405.568	1420.88
1094	d2	3	TRANSPORTING	1420.88	1422.947
1095	d2	3	IDLE	1422.947	1674.285
1096	d2	3	LOADING	1674.285	1690.737
1097	d2	3	BUSY	1690.737	1720.755
1098	d2	3	UNLOADING	1720.755	1737.201
1099	d2	3	TRANSPORTING	1737.201	1739.389
1100	d2	3	IDLE	1739.389	3387.503
1101	e2	3	IDLE	0	1376.084
1102	e2	3	SETUP	1376.084	1388.576
1103	e2	3	LOADING	1388.576	1398.784
1104	e2	3	BUSY	1398.784	1455.614
1105	e2	3	UNLOADING	1455.614	1466.582
1106	e2	3	TRANSPORTING	1466.582	1476.588
1107	e2	3	SETUP	1476.588	1489.08
1108	e2	3	LOADING	1489.08	1500.02
1109	e2	3	BUSY	1500.02	1560.229
1110	e2	3	UNLOADING	1560.229	1571.166
1111	e2	3	TRANSPORTING	1571.166	1581.564
1112	e2	3	SETUP	1581.564	1586.711
1113	e2	3	LOADING	1586.711	1597.217
1114	e2	3	BUSY	1597.217	1652.855
1115	e2	3	UNLOADING	1652.855	1663.626
1116	e2	3	TRANSPORTING	1663.626	1674.285
1117	e2	3	SETUP	1674.285	1679.475
1118	e2	3	LOADING	1679.475	1689.614
1119	e2	3	BUSY	1689.614	1748.436
1120	e2	3	UNLOADING	1748.436	1759.242
1121	e2	3	TRANSPORTING	1759.242	1769.247
1122	e2	3	SETUP	1769.247	1774.619
1123	e2	3	LOADING	1774.619	1784.761
1124	e2	3	BUSY	1784.761	1842.41
1125	e2	3	UNLOADING	1842.41	1852.955
1126	e2	3	TRANSPORTING	1852.955	1863.532
1127	e2	3	SETUP	1863.532	1868.844
1128	e2	3	LOADING	1868.844	1879.028
1129	e2	3	BUSY	1879.028	1934.087
1130	e2	3	UNLOADING	1934.087	1944.248
1131	e2	3	TRANSPORTING	1944.248	1954.426
1132	e2	3	SETUP	1954.426	1959.738
1133	e2	3	LOADING	1959.738	1970.712
1134	e2	3	BUSY	1970.712	2027.062
1135	e2	3	UNLOADING	2027.062	2037.456
1136	e2	3	TRANSPORTING	2037.456	2047.674
1137	e2	3	SETUP	2047.674	2052.985
1138	e2	3	LOADING	2052.985	2063.218
1139	e2	3	BUSY	2063.218	2123.113
1140	e2	3	UNLOADING	2123.113	2133.151
1141	e2	3	TRANSPORTING	2133.151	2143.744
1142	e2	3	SETUP	2143.744	2153.864
1143	e2	3	LOADING	2153.864	2164.516
1144	e2	3	BUSY	2164.516	2175.5
1145	e2	3	UNLOADING	2175.5	2185.707
1146	e2	3	TRANSPORTING	2185.707	2196.082
1147	e2	3	SETUP	2196.082	2206.202
1148	e2	3	LOADING	2206.202	2216.535
1149	e2	3	BUSY	2216.535	2226.978
1150	e2	3	UNLOADING	2226.978	2237.483
1151	e2	3	TRANSPORTING	2237.483	2248.482
1152	e2	3	SETUP	2248.482	2253.936
1153	e2	3	LOADING	2253.936	2264.444
1154	e2	3	BUSY	2264.444	2274.935
1155	e2	3	UNLOADING	2274.935	2285.364
1156	e2	3	TRANSPORTING	2285.364	2295.672
1157	e2	3	SETUP	2295.672	2306.635
1158	e2	3	LOADING	2306.635	2316.844
1159	e2	3	BUSY	2316.844	2372.794
1160	e2	3	UNLOADING	2372.794	2383.343
1161	e2	3	TRANSPORTING	2383.343	2393.898
1162	e2	3	SETUP	2393.898	2406.845
1163	e2	3	LOADING	2406.845	2417.544
1164	e2	3	BUSY	2417.544	2427.749
1165	e2	3	UNLOADING	2427.749	2438.004
1166	e2	3	TRANSPORTING	2438.004	2448.782
1167	e2	3	SETUP	2448.782	2454.273
1168	e2	3	LOADING	2454.273	2465.077
1169	e2	3	BUSY	2465.077	2475.913
1170	e2	3	UNLOADING	2475.913	2486.076
1171	e2	3	TRANSPORTING	2486.076	2496.714
1172	e2	3	SETUP	2496.714	2502.029
1173	e2	3	LOADING	2502.029	2512.237
1174	e2	3	BUSY	2512.237	2523.118
1175	e2	3	UNLOADING	2523.118	2533.825
1176	e2	3	TRANSPORTING	2533.825	2544.548
1177	e2	3	SETUP	2544.548	2555.535
1178	e2	3	LOADING	2555.535	2565.688
1179	e2	3	BUSY	2565.688	2624.597
1180	e2	3	UNLOADING	2624.597	2635.421
1181	e2	3	TRANSPORTING	2635.421	2645.544
1182	e2	3	SETUP	2645.544	2656.531
1183	e2	3	LOADING	2656.531	2667.013
1184	e2	3	BUSY	2667.013	2722.562
1185	e2	3	UNLOADING	2722.562	2733.179
1186	e2	3	TRANSPORTING	2733.179	2743.207
1187	e2	3	SETUP	2743.207	2754.194
1188	e2	3	LOADING	2754.194	2764.267
1189	e2	3	BUSY	2764.267	2819.675
1190	e2	3	UNLOADING	2819.675	2830.354
1191	e2	3	TRANSPORTING	2830.354	2840.634
1192	e2	3	SETUP	2840.634	2851.484
1193	e2	3	LOADING	2851.484	2861.838
1194	e2	3	BUSY	2861.838	2872.437
1195	e2	3	UNLOADING	2872.437	2882.729
1196	e2	3	TRANSPORTING	2882.729	2893.605
1197	e2	3	SETUP	2893.605	2904.455
1198	e2	3	LOADING	2904.455	2914.878
1199	e2	3	BUSY	2914.878	2925.254
1200	e2	3	UNLOADING	2925.254	2935.525
1201	e2	3	TRANSPORTING	2935.525	2946.255
1202	e2	3	SETUP	2946.255	2951.277
1203	e2	3	LOADING	2951.277	2961.734
1204	e2	3	BUSY	2961.734	2972.597
1205	e2	3	UNLOADING	2972.597	2983.499
1206	e2	3	TRANSPORTING	2983.499	2993.561
1207	e2	3	IDLE	2993.561	3246.139
1208	e2	3	SETUP	3246.139	3251.353
1209	e2	3	LOADING	3251.353	3262.352
1210	e2	3	BUSY	3262.352	3272.414
1211	e2	3	UNLOADING	3272.414	3283
1212	e2	3	TRANSPORTING	3283	3293.568
1213	e2	3	SETUP	3293.568	3298.782
1214	e2	3	LOADING	3298.782	3309.689
1215	e2	3	BUSY	3309.689	3319.935
1216	e2	3	UNLOADING	3319.935	3330.184
1217	e2	3	TRANSPORTING	3330.184	3340.891
1218	e2	3	SETUP	3340.891	3346.105
1219	e2	3	LOADING	3346.105	3356.712
1220	e2	3	BUSY	3356.712	3367.027
1221	e2	3	UNLOADING	3367.027	3377.052
1222	e2	3	TRANSPORTING	3377.052	3387.503
1223	a1	4	LOADING	0	21.462
1224	a1	4	BUSY	21.462	255.689
1225	a1	4	UNLOADING	255.689	299.448
1226	a1	4	TRANSPORTING	299.448	301.507
1227	a1	4	LOADING	301.507	321.82
1228	a1	4	BUSY	321.82	555.33
1229	a1	4	UNLOADING	555.33	598.306
1230	a1	4	TRANSPORTING	598.306	600.347
1231	a1	4	LOADING	600.347	620.703
1232	a1	4	BUSY	620.703	857.862
1233	a1	4	UNLOADING	857.862	898.794
1234	a1	4	TRANSPORTING	898.794	900.818
1235	a1	4	LOADING	900.818	921.745
1236	a1	4	BUSY	921.745	1188.047
1237	a1	4	UNLOADING	1188.047	1230.078
1238	a1	4	TRANSPORTING	1230.078	1232.27
1239	a1	4	LOADING	1232.27	1253.446
1240	a1	4	BUSY	1253.446	1526.27
1241	a1	4	UNLOADING	1526.27	1570.203
1242	a1	4	TRANSPORTING	1570.203	1572.205
1243	a1	4	LOADING	1572.205	1593.651
1244	a1	4	BUSY	1593.651	1873.822
1245	a1	4	UNLOADING	1873.822	1916.29
1246	a1	4	TRANSPORTING	1916.29	1918.409
1247	a1	4	LOADING	1918.409	1939.617
1248	a1	4	BUSY	1939.617	2183.733
1249	a1	4	UNLOADING	2183.733	2225.426
1250	a1	4	TRANSPORTING	2225.426	2227.435
1251	a1	4	LOADING	2227.435	2248.963
1252	a1	4	BUSY	2248.963	2529.442
1253	a1	4	UNLOADING	2529.442	2573.071
1254	a1	4	TRANSPORTING	2573.071	2575.193
1255	a1	4	LOADING	2575.193	2596.12
1256	a1	4	BUSY	2596.12	2868.361
1257	a1	4	UNLOADING	2868.361	2910.937
1258	a1	4	TRANSPORTING	2910.937	2913.064
1259	a1	4	LOADING	2913.064	2933.148
1260	a1	4	BUSY	2933.148	3166.667
1261	a1	4	UNLOADING	3166.667	3207.933
1262	a1	4	TRANSPORTING	3207.933	3210.006
1263	a1	4	IDLE	3210.006	3415.44
1264	a1	4	LOADING	3415.44	3435.702
1265	a1	4	BUSY	3435.702	3702.036
1266	a1	4	UNLOADING	3702.036	3745.161
1267	a1	4	TRANSPORTING	3745.161	3747.187
1268	a1	4	LOADING	3747.187	3767.688
1269	a1	4	BUSY	3767.688	4041.144
1270	a1	4	UNLOADING	4041.144	4084.462
1271	a1	4	TRANSPORTING	4084.462	4086.65
1272	a1	4	IDLE	4086.65	7318.611
1273	b1	4	IDLE	0	16
1274	b1	4	LOADING	16	37.462
1275	b1	4	BUSY	37.462	271.689
1276	b1	4	UNLOADING	271.689	315.448
1277	b1	4	TRANSPORTING	315.448	317.507
1278	b1	4	LOADING	317.507	337.82
1279	b1	4	BUSY	337.82	571.33
1280	b1	4	UNLOADING	571.33	614.306
1281	b1	4	TRANSPORTING	614.306	616.347
1282	b1	4	LOADING	616.347	636.703
1283	b1	4	BUSY	636.703	873.862
1284	b1	4	UNLOADING	873.862	914.794
1285	b1	4	TRANSPORTING	914.794	916.818
1286	b1	4	LOADING	916.818	937.745
1287	b1	4	BUSY	937.745	1204.047
1288	b1	4	UNLOADING	1204.047	1246.078
1289	b1	4	TRANSPORTING	1246.078	1248.27
1290	b1	4	LOADING	1248.27	1269.446
1291	b1	4	BUSY	1269.446	1542.27
1292	b1	4	UNLOADING	1542.27	1586.203
1293	b1	4	TRANSPORTING	1586.203	1588.205
1294	b1	4	LOADING	1588.205	1609.651
1295	b1	4	BUSY	1609.651	1846.115
1296	b1	4	UNLOADING	1846.115	1888.583
1297	b1	4	TRANSPORTING	1888.583	1890.701
1298	b1	4	LOADING	1890.701	1911.909
1299	b1	4	BUSY	1911.909	2156.026
1300	b1	4	UNLOADING	2156.026	2197.719
1301	b1	4	TRANSPORTING	2197.719	2199.728
1302	b1	4	LOADING	2199.728	2221.255
1303	b1	4	BUSY	2221.255	2501.734
1304	b1	4	UNLOADING	2501.734	2545.364
1305	b1	4	TRANSPORTING	2545.364	2547.485
1306	b1	4	LOADING	2547.485	2568.413
1307	b1	4	BUSY	2568.413	2840.654
1308	b1	4	UNLOADING	2840.654	2883.23
1309	b1	4	TRANSPORTING	2883.23	2885.356
1310	b1	4	LOADING	2885.356	2905.44
1311	b1	4	BUSY	2905.44	3138.959
1312	b1	4	UNLOADING	3138.959	3180.226
1313	b1	4	TRANSPORTING	3180.226	3182.299
1314	b1	4	LOADING	3182.299	3202.561
1315	b1	4	BUSY	3202.561	3428.277
1316	b1	4	UNLOADING	3428.277	3471.402
1317	b1	4	TRANSPORTING	3471.402	3473.428
1318	b1	4	IDLE	3473.428	3509.139
1319	b1	4	LOADING	3509.139	3529.64
1320	b1	4	BUSY	3529.64	3803.096
1321	b1	4	UNLOADING	3803.096	3846.414
1322	b1	4	TRANSPORTING	3846.414	3848.602
1323	b1	4	IDLE	3848.602	7318.611
1324	c1	4	IDLE	0	301.507
1325	c1	4	LOADING	301.507	317.603
1326	c1	4	BUSY	317.603	348.833
1327	c1	4	UNLOADING	348.833	364.145
1328	c1	4	TRANSPORTING	364.145	366.212
1329	c1	4	IDLE	366.212	466.715
1330	c1	4	LOADING	466.715	483.167
1331	c1	4	BUSY	483.167	513.185
1332	c1	4	UNLOADING	513.185	529.631
1333	c1	4	TRANSPORTING	529.631	531.819
1334	c1	4	IDLE	531.819	564.031
1335	c1	4	LOADING	564.031	580.452
1336	c1	4	BUSY	580.452	613.263
1337	c1	4	UNLOADING	613.263	628.859
1338	c1	4	TRANSPORTING	628.859	630.928
1339	c1	4	LOADING	630.928	646.369
1340	c1	4	BUSY	646.369	677.889
1341	c1	4	UNLOADING	677.889	693.063
1342	c1	4	TRANSPORTING	693.063	695.217
1343	c1	4	IDLE	695.217	760.874
1344	c1	4	LOADING	760.874	776.864
1345	c1	4	BUSY	776.864	807.334
1346	c1	4	UNLOADING	807.334	822.902
1347	c1	4	TRANSPORTING	822.902	824.929
1348	c1	4	IDLE	824.929	856.596
1349	c1	4	LOADING	856.596	872.638
1350	c1	4	BUSY	872.638	905.054
1351	c1	4	UNLOADING	905.054	920.062
1352	c1	4	TRANSPORTING	920.062	922.166
1353	c1	4	LOADING	922.166	938.282
1354	c1	4	BUSY	938.282	968.708
1355	c1	4	UNLOADING	968.708	984.431
1356	c1	4	TRANSPORTING	984.431	986.54
1357	c1	4	IDLE	986.54	1062.046
1358	c1	4	LOADING	1062.046	1077.911
1359	c1	4	BUSY	1077.911	1108.526
1360	c1	4	UNLOADING	1108.526	1124.461
1361	c1	4	TRANSPORTING	1124.461	1126.498
1362	c1	4	IDLE	1126.498	1153.753
1363	c1	4	LOADING	1153.753	1168.769
1364	c1	4	BUSY	1168.769	1199.252
1365	c1	4	UNLOADING	1199.252	1214.519
1366	c1	4	TRANSPORTING	1214.519	1216.627
1367	c1	4	IDLE	1216.627	1890.701
1368	c1	4	LOADING	1890.701	1907.162
1369	c1	4	BUSY	1907.162	1937.898
1370	c1	4	UNLOADING	1937.898	1953.49
1371	c1	4	TRANSPORTING	1953.49	1955.533
1372	c1	4	IDLE	1955.533	2069.958
1373	c1	4	LOADING	2069.958	2085.606
1374	c1	4	BUSY	2085.606	2116.305
1375	c1	4	UNLOADING	2116.305	2132.64
1376	c1	4	TRANSPORTING	2132.64	2134.648
1377	c1	4	IDLE	2134.648	2199.728
1378	c1	4	LOADING	2199.728	2215.616
1379	c1	4	BUSY	2215.616	2247.582
1380	c1	4	UNLOADING	2247.582	2262.761
1381	c1	4	TRANSPORTING	2262.761	2264.892
1382	c1	4	IDLE	2264.892	2362.553
1383	c1	4	LOADING	2362.553	2379.029
1384	c1	4	BUSY	2379.029	2409.65
1385	c1	4	UNLOADING	2409.65	2425.212
1386	c1	4	TRANSPORTING	2425.212	2427.304
1387	c1	4	IDLE	2427.304	2457.549
1388	c1	4	LOADING	2457.549	2473.049
1389	c1	4	BUSY	2473.049	2504.379
1390	c1	4	UNLOADING	2504.379	2520.135
1391	c1	4	TRANSPORTING	2520.135	2522.335
1392	c1	4	IDLE	2522.335	3182.299
1393	c1	4	LOADING	3182.299	3198.245
1394	c1	4	BUSY	3198.245	3230.973
1395	c1	4	UNLOADING	3230.973	3246.735
1396	c1	4	TRANSPORTING	3246.735	3248.833
1397	c1	4	IDLE	3248.833	3350.604
1398	c1	4	LOADING	3350.604	3366.247
1399	c1	4	BUSY	3366.247	3397.171
1400	c1	4	UNLOADING	3397.171	3413.247
1401	c1	4	TRANSPORTING	3413.247	3415.44
1402	c1	4	IDLE	3415.44	3445.373
1403	c1	4	LOADING	3445.373	3460.687
1404	c1	4	BUSY	3460.687	3491.205
1405	c1	4	UNLOADING	3491.205	3507.028
1406	c1	4	TRANSPORTING	3507.028	3509.139
1407	c1	4	IDLE	3509.139	3629.689
1408	c1	4	LOADING	3629.689	3645.571
1409	c1	4	BUSY	3645.571	3677.938
1410	c1	4	UNLOADING	3677.938	3693.987
1411	c1	4	TRANSPORTING	3693.987	3696.028
1412	c1	4	IDLE	3696.028	7318.611
1413	d1	4	IDLE	0	317.507
1414	d1	4	LOADING	317.507	333.603
1415	d1	4	BUSY	333.603	364.833
1416	d1	4	UNLOADING	364.833	380.145
1417	d1	4	TRANSPORTING	380.145	382.212
1418	d1	4	IDLE	382.212	600.347
1419	d1	4	LOADING	600.347	616.798
1420	d1	4	BUSY	616.798	646.817
1421	d1	4	UNLOADING	646.817	663.262
1422	d1	4	TRANSPORTING	663.262	665.45
1423	d1	4	IDLE	665.45	900.818
1424	d1	4	LOADING	900.818	917.239
1425	d1	4	BUSY	917.239	950.05
1426	d1	4	UNLOADING	950.05	965.646
1427	d1	4	TRANSPORTING	965.646	967.716
1428	d1	4	IDLE	967.716	2227.435
1429	d1	4	LOADING	2227.435	2242.876
1430	d1	4	BUSY	2242.876	2274.396
1431	d1	4	UNLOADING	2274.396	2289.57
1432	d1	4	TRANSPORTING	2289.57	2291.724
1433	d1	4	IDLE	2291.724	3210.006
1434	d1	4	LOADING	3210.006	3225.996
1435	d1	4	BUSY	3225.996	3256.467
1436	d1	4	UNLOADING	3256.467	3272.034
1437	d1	4	TRANSPORTING	3272.034	3274.062
1438	d1	4	IDLE	3274.062	3473.428
1439	d1	4	LOADING	3473.428	3489.471
1440	d1	4	BUSY	3489.471	3521.886
1441	d1	4	UNLOADING	3521.886	3536.894
1442	d1	4	TRANSPORTING	3536.894	3538.998
1443	d1	4	IDLE	3538.998	7318.611
1444	e1	4	IDLE	0	366.212
1445	e1	4	SETUP	366.212	378.704
1446	e1	4	LOADING	378.704	388.911
1447	e1	4	BUSY	388.911	445.741
1448	e1	4	UNLOADING	445.741	456.709
1449	e1	4	TRANSPORTING	456.709	466.715
1450	e1	4	SETUP	466.715	472.185
1451	e1	4	LOADING	472.185	483.132
1452	e1	4	BUSY	483.132	543.286
1453	e1	4	UNLOADING	543.286	553.683
1454	e1	4	TRANSPORTING	553.683	564.031
1455	e1	4	IDLE	564.031	665.45
1456	e1	4	SETUP	665.45	670.704
1457	e1	4	LOADING	670.704	680.82
1458	e1	4	BUSY	680.82	740.057
1459	e1	4	UNLOADING	740.057	750.717
1460	e1	4	TRANSPORTING	750.717	760.874
1461	e1	4	LOADING	760.874	771.252
1462	e1	4	BUSY	771.252	827.021
1463	e1	4	UNLOADING	827.021	837.716
1464	e1	4	TRANSPORTING	837.716	848.521
1465	e1	4	IDLE	848.521	967.716
1466	e1	4	LOADING	967.716	977.721
1467	e1	4	BUSY	977.721	1035.598
1468	e1	4	UNLOADING	1035.598	1046.342
1469	e1	4	TRANSPORTING	1046.342	1056.484
1470	e1	4	LOADING	1056.484	1066.966
1471	e1	4	BUSY	1066.966	1124.961
1472	e1	4	UNLOADING	1124.961	1135.538
1473	e1	4	TRANSPORTING	1135.538	1145.743
1474	e1	4	IDLE	1145.743	1232.27
1475	e1	4	SETUP	1232.27	1242.455
1476	e1	4	LOADING	1242.455	1252.466
1477	e1	4	BUSY	1252.466	1262.627
1478	e1	4	UNLOADING	1262.627	1272.805
1479	e1	4	TRANSPORTING	1272.805	1283.345
1480	e1	4	SETUP	1283.345	1288.468
1481	e1	4	LOADING	1288.468	1298.862
1482	e1	4	BUSY	1298.862	1309.08
1483	e1	4	UNLOADING	1309.08	1319.512
1484	e1	4	TRANSPORTING	1319.512	1329.745
1485	e1	4	IDLE	1329.745	1572.205
1486	e1	4	LOADING	1572.205	1583.095
1487	e1	4	BUSY	1583.095	1593.133
1488	e1	4	UNLOADING	1593.133	1603.725
1489	e1	4	TRANSPORTING	1603.725	1614.38
1490	e1	4	SETUP	1614.38	1619.707
1491	e1	4	LOADING	1619.707	1630.691
1492	e1	4	BUSY	1630.691	1640.898
1493	e1	4	UNLOADING	1640.898	1651.272
1494	e1	4	TRANSPORTING	1651.272	1661.736
1495	e1	4	IDLE	1661.736	1918.409
1496	e1	4	SETUP	1918.409	1923.63
1497	e1	4	LOADING	1923.63	1934.134
1498	e1	4	BUSY	1934.134	1945.133
1499	e1	4	UNLOADING	1945.133	1955.764
1500	e1	4	TRANSPORTING	1955.764	1966.673
1501	e1	4	SETUP	1966.673	1977.165
1502	e1	4	LOADING	1977.165	1987.594
1503	e1	4	BUSY	1987.594	2044.288
1504	e1	4	UNLOADING	2044.288	2055.005
1505	e1	4	TRANSPORTING	2055.005	2065.968
1506	e1	4	IDLE	2065.968	2264.892
1507	e1	4	LOADING	2264.892	2275.101
1508	e1	4	BUSY	2275.101	2331.051
1509	e1	4	UNLOADING	2331.051	2341.6
1510	e1	4	TRANSPORTING	2341.6	2352.155
1511	e1	4	SETUP	2352.155	2357.55
1512	e1	4	LOADING	2357.55	2368.249
1513	e1	4	BUSY	2368.249	2424.375
1514	e1	4	UNLOADING	2424.375	2434.629
1515	e1	4	TRANSPORTING	2434.629	2445.407
1516	e1	4	IDLE	2445.407	2547.485
1517	e1	4	SETUP	2547.485	2560.665
1518	e1	4	LOADING	2560.665	2571.468
1519	e1	4	BUSY	2571.468	2582.305
1520	e1	4	UNLOADING	2582.305	2592.468
1521	e1	4	TRANSPORTING	2592.468	2603.105
1522	e1	4	SETUP	2603.105	2608.421
1523	e1	4	LOADING	2608.421	2618.629
1524	e1	4	BUSY	2618.629	2629.509
1525	e1	4	UNLOADING	2629.509	2640.216
1526	e1	4	TRANSPORTING	2640.216	2650.94
1527	e1	4	IDLE	2650.94	2885.356
1528	e1	4	SETUP	2885.356	2890.85
1529	e1	4	LOADING	2890.85	2901.003
1530	e1	4	BUSY	2901.003	2911.713
1531	e1	4	UNLOADING	2911.713	2922.537
1532	e1	4	TRANSPORTING	2922.537	2932.661
1533	e1	4	SETUP	2932.661	2937.902
1534	e1	4	LOADING	2937.902	2948.002
1535	e1	4	BUSY	2948.002	2958.619
1536	e1	4	UNLOADING	2958.619	2968.647
1537	e1	4	TRANSPORTING	2968.647	2979.238
1538	e1	4	IDLE	2979.238	3248.833
1539	e1	4	SETUP	3248.833	3258.907
1540	e1	4	LOADING	3258.907	3269.587
1541	e1	4	BUSY	3269.587	3326.127
1542	e1	4	UNLOADING	3326.127	3336.731
1543	e1	4	TRANSPORTING	3336.731	3347.581
1544	e1	4	LOADING	3347.581	3357.935
1545	e1	4	BUSY	3357.935	3416.227
1546	e1	4	UNLOADING	3416.227	3426.519
1547	e1	4	TRANSPORTING	3426.519	3437.396
1548	e1	4	IDLE	3437.396	3538.998
1549	e1	4	LOADING	3538.998	3549.743
1550	e1	4	BUSY	3549.743	3607.07
1551	e1	4	UNLOADING	3607.07	3617.446
1552	e1	4	TRANSPORTING	3617.446	3627.718
1553	e1	4	IDLE	3627.718	3747.187
1554	e1	4	SETUP	3747.187	3758.074
1555	e1	4	LOADING	3758.074	3768.118
1556	e1	4	BUSY	3768.118	3778.575
1557	e1	4	UNLOADING	3778.575	3789.438
1558	e1	4	TRANSPORTING	3789.438	3800.34
1559	e1	4	IDLE	3800.34	3848.602
1560	e1	4	LOADING	3848.602	3858.665
1561	e1	4	BUSY	3858.665	3869.428
1562	e1	4	UNLOADING	3869.428	3879.856
1563	e1	4	TRANSPORTING	3879.856	3890.855
1564	e1	4	IDLE	3890.855	4086.65
1565	e1	4	LOADING	4086.65	4096.712
1566	e1	4	BUSY	4096.712	4107.298
1567	e1	4	UNLOADING	4107.298	4117.865
1568	e1	4	TRANSPORTING	4117.865	4128.527
1569	e1	4	IDLE	4128.527	7318.611
1570	f1	4	IDLE	0	366.212
1571	f1	4	SETUP	366.212	378.704
1572	f1	4	LOADING	378.704	388.911
1573	f1	4	BUSY	388.911	445.741
1574	f1	4	UNLOADING	445.741	456.709
1575	f1	4	TRANSPORTING	456.709	466.715
1576	f1	4	SETUP	466.715	472.185
1577	f1	4	LOADING	472.185	483.132
1578	f1	4	BUSY	483.132	543.286
1579	f1	4	UNLOADING	543.286	553.683
1580	f1	4	TRANSPORTING	553.683	564.031
1581	f1	4	IDLE	564.031	665.45
1582	f1	4	SETUP	665.45	670.704
1583	f1	4	LOADING	670.704	680.82
1584	f1	4	BUSY	680.82	740.057
1585	f1	4	UNLOADING	740.057	750.717
1586	f1	4	TRANSPORTING	750.717	760.874
1587	f1	4	SETUP	760.874	765.944
1588	f1	4	LOADING	765.944	776.639
1589	f1	4	BUSY	776.639	836.068
1590	f1	4	UNLOADING	836.068	846.073
1591	f1	4	TRANSPORTING	846.073	856.596
1592	f1	4	IDLE	856.596	967.716
1593	f1	4	SETUP	967.716	972.787
1594	f1	4	LOADING	972.787	983.268
1595	f1	4	BUSY	983.268	1041.264
1596	f1	4	UNLOADING	1041.264	1051.841
1597	f1	4	TRANSPORTING	1051.841	1062.046
1598	f1	4	SETUP	1062.046	1067.138
1599	f1	4	LOADING	1067.138	1077.149
1600	f1	4	BUSY	1077.149	1133.034
1601	f1	4	UNLOADING	1133.034	1143.212
1602	f1	4	TRANSPORTING	1143.212	1153.753
1603	f1	4	IDLE	1153.753	1232.27
1604	f1	4	SETUP	1232.27	1244.565
1605	f1	4	LOADING	1244.565	1254.959
1606	f1	4	BUSY	1254.959	1265.177
1607	f1	4	UNLOADING	1265.177	1275.609
1608	f1	4	TRANSPORTING	1275.609	1285.842
1609	f1	4	SETUP	1285.842	1290.861
1610	f1	4	LOADING	1290.861	1301.454
1611	f1	4	BUSY	1301.454	1312.109
1612	f1	4	UNLOADING	1312.109	1322.229
1613	f1	4	TRANSPORTING	1322.229	1332.881
1614	f1	4	IDLE	1332.881	1572.205
1615	f1	4	SETUP	1572.205	1577.308
1616	f1	4	LOADING	1577.308	1587.683
1617	f1	4	BUSY	1587.683	1598.146
1618	f1	4	UNLOADING	1598.146	1608.48
1619	f1	4	TRANSPORTING	1608.48	1618.923
1620	f1	4	SETUP	1618.923	1624.422
1621	f1	4	LOADING	1624.422	1635.053
1622	f1	4	BUSY	1635.053	1645.962
1623	f1	4	UNLOADING	1645.962	1656.47
1624	f1	4	TRANSPORTING	1656.47	1666.961
1625	f1	4	IDLE	1666.961	1918.409
1626	f1	4	SETUP	1918.409	1923.563
1627	f1	4	LOADING	1923.563	1934.28
1628	f1	4	BUSY	1934.28	1945.242
1629	f1	4	UNLOADING	1945.242	1955.452
1630	f1	4	TRANSPORTING	1955.452	1965.625
1631	f1	4	SETUP	1965.625	1978.291
1632	f1	4	LOADING	1978.291	1988.879
1633	f1	4	BUSY	1988.879	2048.219
1634	f1	4	UNLOADING	2048.219	2058.918
1635	f1	4	TRANSPORTING	2058.918	2069.123
1636	f1	4	IDLE	2069.123	2264.892
1637	f1	4	SETUP	2264.892	2270.281
1638	f1	4	LOADING	2270.281	2280.506
1639	f1	4	BUSY	2280.506	2340.913
1640	f1	4	UNLOADING	2340.913	2351.717
1641	f1	4	TRANSPORTING	2351.717	2362.553
1642	f1	4	LOADING	2362.553	2372.716
1643	f1	4	BUSY	2372.716	2431.222
1644	f1	4	UNLOADING	2431.222	2441.231
1645	f1	4	TRANSPORTING	2441.231	2451.862
1646	f1	4	IDLE	2451.862	2547.485
1647	f1	4	SETUP	2547.485	2560.541
1648	f1	4	LOADING	2560.541	2571.249
1649	f1	4	BUSY	2571.249	2581.972
1650	f1	4	UNLOADING	2581.972	2592.481
1651	f1	4	TRANSPORTING	2592.481	2603.468
1652	f1	4	SETUP	2603.468	2608.824
1653	f1	4	LOADING	2608.824	2619.648
1654	f1	4	BUSY	2619.648	2629.771
1655	f1	4	UNLOADING	2629.771	2640.388
1656	f1	4	TRANSPORTING	2640.388	2650.87
1657	f1	4	IDLE	2650.87	2885.356
1658	f1	4	SETUP	2885.356	2890.665
1659	f1	4	LOADING	2890.665	2900.693
1660	f1	4	BUSY	2900.693	2911.284
1661	f1	4	UNLOADING	2911.284	2921.357
1662	f1	4	TRANSPORTING	2921.357	2931.431
1663	f1	4	SETUP	2931.431	2936.571
1664	f1	4	LOADING	2936.571	2947.175
1665	f1	4	BUSY	2947.175	2958.025
1666	f1	4	UNLOADING	2958.025	2968.379
1667	f1	4	TRANSPORTING	2968.379	2978.977
1668	f1	4	IDLE	2978.977	3248.833
1669	f1	4	SETUP	3248.833	3261.885
1670	f1	4	LOADING	3261.885	3272.629
1671	f1	4	BUSY	3272.629	3329.957
1672	f1	4	UNLOADING	3329.957	3340.333
1673	f1	4	TRANSPORTING	3340.333	3350.604
1674	f1	4	SETUP	3350.604	3356.047
1675	f1	4	LOADING	3356.047	3366.091
1676	f1	4	BUSY	3366.091	3423.608
1677	f1	4	UNLOADING	3423.608	3434.471
1678	f1	4	TRANSPORTING	3434.471	3445.373
1679	f1	4	IDLE	3445.373	3538.998
1680	f1	4	LOADING	3538.998	3549.061
1681	f1	4	BUSY	3549.061	3608.262
1682	f1	4	UNLOADING	3608.262	3618.69
1683	f1	4	TRANSPORTING	3618.69	3629.689
1684	f1	4	IDLE	3629.689	3747.187
1685	f1	4	SETUP	3747.187	3757.774
1686	f1	4	LOADING	3757.774	3768.341
1687	f1	4	BUSY	3768.341	3779.003
1688	f1	4	UNLOADING	3779.003	3789.91
1689	f1	4	TRANSPORTING	3789.91	3800.157
1690	f1	4	IDLE	3800.157	3848.602
1691	f1	4	LOADING	3848.602	3858.851
1692	f1	4	BUSY	3858.851	3869.557
1693	f1	4	UNLOADING	3869.557	3879.895
1694	f1	4	TRANSPORTING	3879.895	3890.502
1695	f1	4	IDLE	3890.502	4086.65
1696	f1	4	LOADING	4086.65	4096.965
1697	f1	4	BUSY	4096.965	4106.99
1698	f1	4	UNLOADING	4106.99	4117.441
1699	f1	4	TRANSPORTING	4117.441	4127.81
1700	f1	4	IDLE	4127.81	7318.611
1701	g1	4	IDLE	0	366.212
1702	g1	4	SETUP	366.212	378.704
1703	g1	4	LOADING	378.704	388.911
1704	g1	4	BUSY	388.911	445.741
1705	g1	4	UNLOADING	445.741	456.709
1706	g1	4	TRANSPORTING	456.709	466.715
1707	g1	4	LOADING	466.715	477.679
1708	g1	4	BUSY	477.679	537.848
1709	g1	4	UNLOADING	537.848	548.795
1710	g1	4	TRANSPORTING	548.795	559.732
1711	g1	4	IDLE	559.732	665.45
1712	g1	4	LOADING	665.45	675.847
1713	g1	4	BUSY	675.847	732.759
1714	g1	4	UNLOADING	732.759	743.053
1715	g1	4	TRANSPORTING	743.053	753.559
1716	g1	4	LOADING	753.559	763.675
1717	g1	4	BUSY	763.675	822.913
1718	g1	4	UNLOADING	822.913	833.573
1719	g1	4	TRANSPORTING	833.573	843.73
1720	g1	4	IDLE	843.73	967.716
1721	g1	4	LOADING	967.716	978.094
1722	g1	4	BUSY	978.094	1033.863
1723	g1	4	UNLOADING	1033.863	1044.558
1724	g1	4	TRANSPORTING	1044.558	1055.363
1725	g1	4	LOADING	1055.363	1065.368
1726	g1	4	BUSY	1065.368	1123.245
1727	g1	4	UNLOADING	1123.245	1133.989
1728	g1	4	TRANSPORTING	1133.989	1144.131
1729	g1	4	IDLE	1144.131	1232.27
1730	g1	4	SETUP	1232.27	1244.924
1731	g1	4	LOADING	1244.924	1255.501
1732	g1	4	BUSY	1255.501	1265.706
1733	g1	4	UNLOADING	1265.706	1276.329
1734	g1	4	TRANSPORTING	1276.329	1286.514
1735	g1	4	SETUP	1286.514	1291.594
1736	g1	4	LOADING	1291.594	1301.772
1737	g1	4	BUSY	1301.772	1312.313
1738	g1	4	UNLOADING	1312.313	1323.287
1739	g1	4	TRANSPORTING	1323.287	1333.532
1740	g1	4	IDLE	1333.532	1572.205
1741	g1	4	LOADING	1572.205	1582.599
1742	g1	4	BUSY	1582.599	1592.817
1743	g1	4	UNLOADING	1592.817	1603.249
1744	g1	4	TRANSPORTING	1603.249	1613.482
1745	g1	4	SETUP	1613.482	1618.501
1746	g1	4	LOADING	1618.501	1629.093
1747	g1	4	BUSY	1629.093	1639.749
1748	g1	4	UNLOADING	1639.749	1649.868
1749	g1	4	TRANSPORTING	1649.868	1660.521
1750	g1	4	IDLE	1660.521	1918.409
1751	g1	4	SETUP	1918.409	1923.512
1752	g1	4	LOADING	1923.512	1933.887
1753	g1	4	BUSY	1933.887	1944.35
1754	g1	4	UNLOADING	1944.35	1954.684
1755	g1	4	TRANSPORTING	1954.684	1965.127
1756	g1	4	SETUP	1965.127	1978.326
1757	g1	4	LOADING	1978.326	1988.956
1758	g1	4	BUSY	1988.956	2048.959
1759	g1	4	UNLOADING	2048.959	2059.466
1760	g1	4	TRANSPORTING	2059.466	2069.958
1761	g1	4	IDLE	2069.958	2264.892
1762	g1	4	SETUP	2264.892	2270.046
1763	g1	4	LOADING	2270.046	2280.763
1764	g1	4	BUSY	2280.763	2341.057
1765	g1	4	UNLOADING	2341.057	2351.266
1766	g1	4	TRANSPORTING	2351.266	2361.439
1767	g1	4	SETUP	2361.439	2366.717
1768	g1	4	LOADING	2366.717	2377.304
1769	g1	4	BUSY	2377.304	2436.645
1770	g1	4	UNLOADING	2436.645	2447.344
1771	g1	4	TRANSPORTING	2447.344	2457.549
1772	g1	4	IDLE	2457.549	2547.485
1773	g1	4	SETUP	2547.485	2560.419
1774	g1	4	LOADING	2560.419	2570.644
1775	g1	4	BUSY	2570.644	2581.627
1776	g1	4	UNLOADING	2581.627	2592.43
1777	g1	4	TRANSPORTING	2592.43	2603.267
1778	g1	4	SETUP	2603.267	2608.585
1779	g1	4	LOADING	2608.585	2618.594
1780	g1	4	BUSY	2618.594	2629.225
1781	g1	4	UNLOADING	2629.225	2639.433
1782	g1	4	TRANSPORTING	2639.433	2650.314
1783	g1	4	IDLE	2650.314	2885.356
1784	g1	4	LOADING	2885.356	2896.063
1785	g1	4	BUSY	2896.063	2906.786
1786	g1	4	UNLOADING	2906.786	2917.296
1787	g1	4	TRANSPORTING	2917.296	2928.283
1788	g1	4	SETUP	2928.283	2933.638
1789	g1	4	LOADING	2933.638	2944.462
1790	g1	4	BUSY	2944.462	2954.586
1791	g1	4	UNLOADING	2954.586	2965.203
1792	g1	4	TRANSPORTING	2965.203	2975.685
1793	g1	4	IDLE	2975.685	3248.833
1794	g1	4	SETUP	3248.833	3259.45
1795	g1	4	LOADING	3259.45	3269.478
1796	g1	4	BUSY	3269.478	3327.731
1797	g1	4	UNLOADING	3327.731	3337.804
1798	g1	4	TRANSPORTING	3337.804	3347.878
1799	g1	4	LOADING	3347.878	3358.558
1800	g1	4	BUSY	3358.558	3415.098
1801	g1	4	UNLOADING	3415.098	3425.702
1802	g1	4	TRANSPORTING	3425.702	3436.552
1803	g1	4	IDLE	3436.552	3538.998
1804	g1	4	LOADING	3538.998	3549.352
1805	g1	4	BUSY	3549.352	3607.645
1806	g1	4	UNLOADING	3607.645	3617.937
1807	g1	4	TRANSPORTING	3617.937	3628.813
1808	g1	4	IDLE	3628.813	3747.187
1809	g1	4	SETUP	3747.187	3759.695
1810	g1	4	LOADING	3759.695	3770.071
1811	g1	4	BUSY	3770.071	3780.342
1812	g1	4	UNLOADING	3780.342	3791.072
1813	g1	4	TRANSPORTING	3791.072	3801.959
1814	g1	4	IDLE	3801.959	3848.602
1815	g1	4	SETUP	3848.602	3853.831
1816	g1	4	LOADING	3853.831	3864.693
1817	g1	4	BUSY	3864.693	3875.595
1818	g1	4	UNLOADING	3875.595	3885.658
1819	g1	4	TRANSPORTING	3885.658	3896.422
1820	g1	4	IDLE	3896.422	4086.65
1821	g1	4	LOADING	4086.65	4097.078
1822	g1	4	BUSY	4097.078	4108.077
1823	g1	4	UNLOADING	4108.077	4118.139
1824	g1	4	TRANSPORTING	4118.139	4128.725
1825	g1	4	IDLE	4128.725	7318.611
1826	a2	4	IDLE	0	1286.514
1827	a2	4	LOADING	1286.514	1307.975
1828	a2	4	BUSY	1307.975	1542.202
1829	a2	4	UNLOADING	1542.202	1585.962
1830	a2	4	TRANSPORTING	1585.962	1588.021
1831	a2	4	IDLE	1588.021	1618.923
1832	a2	4	LOADING	1618.923	1639.236
1833	a2	4	BUSY	1639.236	1872.746
1834	a2	4	UNLOADING	1872.746	1915.722
1835	a2	4	TRANSPORTING	1915.722	1917.763
1836	a2	4	IDLE	1917.763	1966.673
1837	a2	4	LOADING	1966.673	1987.029
1838	a2	4	BUSY	1987.029	2224.188
1839	a2	4	UNLOADING	2224.188	2265.121
1840	a2	4	TRANSPORTING	2265.121	2267.145
1841	a2	4	IDLE	2267.145	2291.843
1842	a2	4	LOADING	2291.843	2312.769
1843	a2	4	BUSY	2312.769	2579.071
1844	a2	4	UNLOADING	2579.071	2621.102
1845	a2	4	TRANSPORTING	2621.102	2623.294
1846	a2	4	IDLE	2623.294	2650.94
1847	a2	4	LOADING	2650.94	2672.115
1848	a2	4	BUSY	2672.115	2914.872
1849	a2	4	UNLOADING	2914.872	2958.804
1850	a2	4	TRANSPORTING	2958.804	2960.806
1851	a2	4	LOADING	2960.806	2982.253
1852	a2	4	BUSY	2982.253	3218.717
1853	a2	4	UNLOADING	3218.717	3261.184
1854	a2	4	TRANSPORTING	3261.184	3263.303
1855	a2	4	LOADING	3263.303	3284.511
1856	a2	4	BUSY	3284.511	3528.628
1857	a2	4	UNLOADING	3528.628	3570.32
1858	a2	4	TRANSPORTING	3570.32	3572.329
1859	a2	4	IDLE	3572.329	3648.413
1860	a2	4	LOADING	3648.413	3669.941
1861	a2	4	BUSY	3669.941	3950.42
1862	a2	4	UNLOADING	3950.42	3994.049
1863	a2	4	TRANSPORTING	3994.049	3996.171
1864	a2	4	LOADING	3996.171	4017.098
1865	a2	4	BUSY	4017.098	4246.086
1866	a2	4	UNLOADING	4246.086	4288.662
1867	a2	4	TRANSPORTING	4288.662	4290.788
1868	a2	4	LOADING	4290.788	4310.873
1869	a2	4	BUSY	4310.873	4544.392
1870	a2	4	UNLOADING	4544.392	4585.658
1871	a2	4	TRANSPORTING	4585.658	4587.731
1872	a2	4	IDLE	4587.731	5004.752
1873	a2	4	LOADING	5004.752	5025.015
1874	a2	4	BUSY	5025.015	5291.348
1875	a2	4	UNLOADING	5291.348	5334.474
1876	a2	4	TRANSPORTING	5334.474	5336.5
1877	a2	4	IDLE	5336.5	5455.652
1878	a2	4	LOADING	5455.652	5476.153
1879	a2	4	BUSY	5476.153	5749.609
1880	a2	4	UNLOADING	5749.609	5792.927
1881	a2	4	TRANSPORTING	5792.927	5795.115
1882	a2	4	IDLE	5795.115	5900.239
1883	a2	4	LOADING	5900.239	5921.953
1884	a2	4	BUSY	5921.953	6186.866
1885	a2	4	UNLOADING	6186.866	6229.303
1886	a2	4	TRANSPORTING	6229.303	6231.326
1887	a2	4	IDLE	6231.326	6366.737
1888	a2	4	LOADING	6366.737	6387.926
1889	a2	4	BUSY	6387.926	6656.057
1890	a2	4	UNLOADING	6656.057	6698.392
1891	a2	4	TRANSPORTING	6698.392	6700.481
1892	a2	4	IDLE	6700.481	6826.84
1893	a2	4	LOADING	6826.84	6848.472
1894	a2	4	BUSY	6848.472	7115.033
1895	a2	4	UNLOADING	7115.033	7157.818
1896	a2	4	TRANSPORTING	7157.818	7159.835
1897	a2	4	IDLE	7159.835	7318.611
1898	b2	4	IDLE	0	1333.532
1899	b2	4	LOADING	1333.532	1354.994
1900	b2	4	BUSY	1354.994	1589.221
1901	b2	4	UNLOADING	1589.221	1632.98
1902	b2	4	TRANSPORTING	1632.98	1635.039
1903	b2	4	IDLE	1635.039	1666.961
1904	b2	4	LOADING	1666.961	1687.275
1905	b2	4	BUSY	1687.275	1920.784
1906	b2	4	UNLOADING	1920.784	1963.76
1907	b2	4	TRANSPORTING	1963.76	1965.801
1908	b2	4	IDLE	1965.801	2011.072
1909	b2	4	LOADING	2011.072	2031.428
1910	b2	4	BUSY	2031.428	2311.261
1911	b2	4	UNLOADING	2311.261	2352.193
1912	b2	4	TRANSPORTING	2352.193	2354.217
1913	b2	4	IDLE	2354.217	2603.468
1914	b2	4	LOADING	2603.468	2624.395
1915	b2	4	BUSY	2624.395	2856.901
1916	b2	4	UNLOADING	2856.901	2898.932
1917	b2	4	TRANSPORTING	2898.932	2901.125
1918	b2	4	LOADING	2901.125	2922.3
1919	b2	4	BUSY	2922.3	3195.125
1920	b2	4	UNLOADING	3195.125	3239.057
1921	b2	4	TRANSPORTING	3239.057	3241.059
1922	b2	4	LOADING	3241.059	3262.506
1923	b2	4	BUSY	3262.506	3542.677
1924	b2	4	UNLOADING	3542.677	3585.145
1925	b2	4	TRANSPORTING	3585.145	3587.263
1926	b2	4	IDLE	3587.263	3801.959
1927	b2	4	LOADING	3801.959	3823.167
1928	b2	4	BUSY	3823.167	4067.284
1929	b2	4	UNLOADING	4067.284	4108.977
1930	b2	4	TRANSPORTING	4108.977	4110.985
1931	b2	4	IDLE	4110.985	4116.687
1932	b2	4	LOADING	4116.687	4138.215
1933	b2	4	BUSY	4138.215	4418.694
1934	b2	4	UNLOADING	4418.694	4462.323
1935	b2	4	TRANSPORTING	4462.323	4464.445
1936	b2	4	IDLE	4464.445	4552.729
1937	b2	4	LOADING	4552.729	4573.657
1938	b2	4	BUSY	4573.657	4845.898
1939	b2	4	UNLOADING	4845.898	4888.474
1940	b2	4	TRANSPORTING	4888.474	4890.6
1941	b2	4	IDLE	4890.6	7318.611
1942	c2	4	IDLE	0	1588.021
1943	c2	4	LOADING	1588.021	1604.117
1944	c2	4	BUSY	1604.117	1635.347
1945	c2	4	UNLOADING	1635.347	1650.659
1946	c2	4	TRANSPORTING	1650.659	1652.725
1947	c2	4	IDLE	1652.725	1917.763
1948	c2	4	LOADING	1917.763	1934.214
1949	c2	4	BUSY	1934.214	1964.233
1950	c2	4	UNLOADING	1964.233	1980.678
1951	c2	4	TRANSPORTING	1980.678	1982.866
1952	c2	4	LOADING	1982.866	1999.287
1953	c2	4	BUSY	1999.287	2032.098
1954	c2	4	UNLOADING	2032.098	2047.694
1955	c2	4	TRANSPORTING	2047.694	2049.764
1956	c2	4	IDLE	2049.764	2227.554
1957	c2	4	LOADING	2227.554	2242.995
1958	c2	4	BUSY	2242.995	2274.515
1959	c2	4	UNLOADING	2274.515	2289.689
1960	c2	4	TRANSPORTING	2289.689	2291.843
1961	c2	4	IDLE	2291.843	2666.743
1962	c2	4	LOADING	2666.743	2682.733
1963	c2	4	BUSY	2682.733	2713.203
1964	c2	4	UNLOADING	2713.203	2728.771
1965	c2	4	TRANSPORTING	2728.771	2730.799
1966	c2	4	IDLE	2730.799	2901.125
1967	c2	4	LOADING	2901.125	2917.167
1968	c2	4	BUSY	2917.167	2949.583
1969	c2	4	UNLOADING	2949.583	2964.59
1970	c2	4	TRANSPORTING	2964.59	2966.695
1971	c2	4	IDLE	2966.695	3139.968
1972	c2	4	LOADING	3139.968	3156.084
1973	c2	4	BUSY	3156.084	3186.51
1974	c2	4	UNLOADING	3186.51	3202.233
1975	c2	4	TRANSPORTING	3202.233	3204.342
1976	c2	4	IDLE	3204.342	3263.303
1977	c2	4	LOADING	3263.303	3279.168
1978	c2	4	BUSY	3279.168	3309.783
1979	c2	4	UNLOADING	3309.783	3325.718
1980	c2	4	TRANSPORTING	3325.718	3327.755
1981	c2	4	IDLE	3327.755	3572.329
1982	c2	4	LOADING	3572.329	3587.345
1983	c2	4	BUSY	3587.345	3617.828
1984	c2	4	UNLOADING	3617.828	3633.095
1985	c2	4	TRANSPORTING	3633.095	3635.204
1986	c2	4	IDLE	3635.204	4051.855
1987	c2	4	LOADING	4051.855	4068.316
1988	c2	4	BUSY	4068.316	4099.052
1989	c2	4	UNLOADING	4099.052	4114.644
1990	c2	4	TRANSPORTING	4114.644	4116.687
1991	c2	4	IDLE	4116.687	4290.788
1992	c2	4	LOADING	4290.788	4306.436
1993	c2	4	BUSY	4306.436	4337.136
1994	c2	4	UNLOADING	4337.136	4353.471
1995	c2	4	TRANSPORTING	4353.471	4355.478
1996	c2	4	IDLE	4355.478	4487.565
1997	c2	4	LOADING	4487.565	4503.454
1998	c2	4	BUSY	4503.454	4535.419
1999	c2	4	UNLOADING	4535.419	4550.599
2000	c2	4	TRANSPORTING	4550.599	4552.729
2001	c2	4	IDLE	4552.729	4587.731
2002	c2	4	LOADING	4587.731	4604.208
2003	c2	4	BUSY	4604.208	4634.828
2004	c2	4	UNLOADING	4634.828	4650.39
2005	c2	4	TRANSPORTING	4650.39	4652.483
2006	c2	4	IDLE	4652.483	4939.966
2007	c2	4	LOADING	4939.966	4955.467
2008	c2	4	BUSY	4955.467	4986.796
2009	c2	4	UNLOADING	4986.796	5002.553
2010	c2	4	TRANSPORTING	5002.553	5004.752
2011	c2	4	IDLE	5004.752	5389.118
2012	c2	4	LOADING	5389.118	5405.064
2013	c2	4	BUSY	5405.064	5437.793
2014	c2	4	UNLOADING	5437.793	5453.554
2015	c2	4	TRANSPORTING	5453.554	5455.652
2016	c2	4	IDLE	5455.652	5835.403
2017	c2	4	LOADING	5835.403	5851.046
2018	c2	4	BUSY	5851.046	5881.971
2019	c2	4	UNLOADING	5881.971	5898.047
2020	c2	4	TRANSPORTING	5898.047	5900.239
2021	c2	4	IDLE	5900.239	6302.97
2022	c2	4	LOADING	6302.97	6318.285
2023	c2	4	BUSY	6318.285	6348.803
2024	c2	4	UNLOADING	6348.803	6364.626
2025	c2	4	TRANSPORTING	6364.626	6366.737
2026	c2	4	IDLE	6366.737	6760.501
2027	c2	4	LOADING	6760.501	6776.383
2028	c2	4	BUSY	6776.383	6808.751
2029	c2	4	UNLOADING	6808.751	6824.799
2030	c2	4	TRANSPORTING	6824.799	6826.84
2031	c2	4	IDLE	6826.84	7318.611
2032	d2	4	IDLE	0	1635.039
2033	d2	4	LOADING	1635.039	1651.135
2034	d2	4	BUSY	1651.135	1682.365
2035	d2	4	UNLOADING	1682.365	1697.677
2036	d2	4	TRANSPORTING	1697.677	1699.743
2037	d2	4	IDLE	1699.743	1945.968
2038	d2	4	LOADING	1945.968	1962.42
2039	d2	4	BUSY	1962.42	1992.438
2040	d2	4	UNLOADING	1992.438	2008.884
2041	d2	4	TRANSPORTING	2008.884	2011.072
2042	d2	4	IDLE	2011.072	2267.145
2043	d2	4	LOADING	2267.145	2283.566
2044	d2	4	BUSY	2283.566	2316.377
2045	d2	4	UNLOADING	2316.377	2331.973
2046	d2	4	TRANSPORTING	2331.973	2334.042
2047	d2	4	IDLE	2334.042	2960.806
2048	d2	4	LOADING	2960.806	2976.247
2049	d2	4	BUSY	2976.247	3007.767
2050	d2	4	UNLOADING	3007.767	3022.941
2051	d2	4	TRANSPORTING	3022.941	3025.095
2052	d2	4	IDLE	3025.095	3584.358
2053	d2	4	LOADING	3584.358	3600.348
2054	d2	4	BUSY	3600.348	3630.818
2055	d2	4	UNLOADING	3630.818	3646.385
2056	d2	4	TRANSPORTING	3646.385	3648.413
2057	d2	4	IDLE	3648.413	4110.985
2058	d2	4	LOADING	4110.985	4127.028
2059	d2	4	BUSY	4127.028	4159.444
2060	d2	4	UNLOADING	4159.444	4174.451
2061	d2	4	TRANSPORTING	4174.451	4176.556
2062	d2	4	IDLE	4176.556	7318.611
2063	e2	4	IDLE	0	1652.725
2064	e2	4	SETUP	1652.725	1665.217
2065	e2	4	LOADING	1665.217	1675.425
2066	e2	4	BUSY	1675.425	1732.255
2067	e2	4	UNLOADING	1732.255	1743.223
2068	e2	4	TRANSPORTING	1743.223	1753.229
2069	e2	4	SETUP	1753.229	1758.699
2070	e2	4	LOADING	1758.699	1769.646
2071	e2	4	BUSY	1769.646	1829.8
2072	e2	4	UNLOADING	1829.8	1840.197
2073	e2	4	TRANSPORTING	1840.197	1850.545
2074	e2	4	SETUP	1850.545	1855.798
2075	e2	4	LOADING	1855.798	1865.914
2076	e2	4	BUSY	1865.914	1925.152
2077	e2	4	UNLOADING	1925.152	1935.812
2078	e2	4	TRANSPORTING	1935.812	1945.968
2079	e2	4	SETUP	1945.968	1951.038
2080	e2	4	LOADING	1951.038	1961.733
2081	e2	4	BUSY	1961.733	2021.162
2082	e2	4	UNLOADING	2021.162	2031.167
2083	e2	4	TRANSPORTING	2031.167	2041.69
2084	e2	4	SETUP	2041.69	2046.76
2085	e2	4	LOADING	2046.76	2056.902
2086	e2	4	BUSY	2056.902	2114.552
2087	e2	4	UNLOADING	2114.552	2125.096
2088	e2	4	TRANSPORTING	2125.096	2135.673
2089	e2	4	SETUP	2135.673	2140.743
2090	e2	4	LOADING	2140.743	2151.367
2091	e2	4	BUSY	2151.367	2207.382
2092	e2	4	UNLOADING	2207.382	2217.393
2093	e2	4	TRANSPORTING	2217.393	2227.554
2094	e2	4	SETUP	2227.554	2232.624
2095	e2	4	LOADING	2232.624	2243.164
2096	e2	4	BUSY	2243.164	2303.52
2097	e2	4	UNLOADING	2303.52	2313.766
2098	e2	4	TRANSPORTING	2313.766	2324.16
2099	e2	4	SETUP	2324.16	2329.23
2100	e2	4	LOADING	2329.23	2339.662
2101	e2	4	BUSY	2339.662	2395.945
2102	e2	4	UNLOADING	2395.945	2406.835
2103	e2	4	TRANSPORTING	2406.835	2416.873
2104	e2	4	SETUP	2416.873	2429.659
2105	e2	4	LOADING	2429.659	2439.779
2106	e2	4	BUSY	2439.779	2450.431
2107	e2	4	UNLOADING	2450.431	2461.416
2108	e2	4	TRANSPORTING	2461.416	2471.622
2109	e2	4	SETUP	2471.622	2476.854
2110	e2	4	LOADING	2476.854	2487.188
2111	e2	4	BUSY	2487.188	2497.631
2112	e2	4	UNLOADING	2497.631	2508.135
2113	e2	4	TRANSPORTING	2508.135	2519.134
2114	e2	4	SETUP	2519.134	2524.589
2115	e2	4	LOADING	2524.589	2535.097
2116	e2	4	BUSY	2535.097	2545.588
2117	e2	4	UNLOADING	2545.588	2556.017
2118	e2	4	TRANSPORTING	2556.017	2566.325
2119	e2	4	SETUP	2566.325	2579.48
2120	e2	4	LOADING	2579.48	2589.689
2121	e2	4	BUSY	2589.689	2645.639
2122	e2	4	UNLOADING	2645.639	2656.188
2123	e2	4	TRANSPORTING	2656.188	2666.743
2124	e2	4	SETUP	2666.743	2679.69
2125	e2	4	LOADING	2679.69	2690.389
2126	e2	4	BUSY	2690.389	2700.594
2127	e2	4	UNLOADING	2700.594	2710.849
2128	e2	4	TRANSPORTING	2710.849	2721.627
2129	e2	4	SETUP	2721.627	2734.574
2130	e2	4	LOADING	2734.574	2745.557
2131	e2	4	BUSY	2745.557	2756.361
2132	e2	4	UNLOADING	2756.361	2767.197
2133	e2	4	TRANSPORTING	2767.197	2777.36
2134	e2	4	SETUP	2777.36	2790.307
2135	e2	4	LOADING	2790.307	2800.316
2136	e2	4	BUSY	2800.316	2810.947
2137	e2	4	UNLOADING	2810.947	2821.155
2138	e2	4	TRANSPORTING	2821.155	2832.035
2139	e2	4	SETUP	2832.035	2844.903
2140	e2	4	LOADING	2844.903	2855.413
2141	e2	4	BUSY	2855.413	2915.842
2142	e2	4	UNLOADING	2915.842	2925.995
2143	e2	4	TRANSPORTING	2925.995	2936.706
2144	e2	4	SETUP	2936.706	2949.574
2145	e2	4	LOADING	2949.574	2959.697
2146	e2	4	BUSY	2959.697	3018.091
2147	e2	4	UNLOADING	3018.091	3028.572
2148	e2	4	TRANSPORTING	3028.572	3038.672
2149	e2	4	SETUP	3038.672	3051.54
2150	e2	4	LOADING	3051.54	3061.568
2151	e2	4	BUSY	3061.568	3119.821
2152	e2	4	UNLOADING	3119.821	3129.894
2153	e2	4	TRANSPORTING	3129.894	3139.968
2154	e2	4	SETUP	3139.968	3145.108
2155	e2	4	LOADING	3145.108	3155.712
2156	e2	4	BUSY	3155.712	3215.385
2157	e2	4	UNLOADING	3215.385	3225.739
2158	e2	4	TRANSPORTING	3225.739	3236.338
2159	e2	4	SETUP	3236.338	3241.776
2160	e2	4	LOADING	3241.776	3252.52
2161	e2	4	BUSY	3252.52	3309.848
2162	e2	4	UNLOADING	3309.848	3320.224
2163	e2	4	TRANSPORTING	3320.224	3330.495
2164	e2	4	SETUP	3330.495	3341.382
2165	e2	4	LOADING	3341.382	3351.426
2166	e2	4	BUSY	3351.426	3361.883
2167	e2	4	UNLOADING	3361.883	3372.746
2168	e2	4	TRANSPORTING	3372.746	3383.648
2169	e2	4	SETUP	3383.648	3394.534
2170	e2	4	LOADING	3394.534	3405.298
2171	e2	4	BUSY	3405.298	3415.726
2172	e2	4	UNLOADING	3415.726	3426.725
2173	e2	4	TRANSPORTING	3426.725	3436.787
2174	e2	4	SETUP	3436.787	3442.071
2175	e2	4	LOADING	3442.071	3452.733
2176	e2	4	BUSY	3452.733	3463.64
2177	e2	4	UNLOADING	3463.64	3473.887
2178	e2	4	TRANSPORTING	3473.887	3484.135
2179	e2	4	SETUP	3484.135	3496.54
2180	e2	4	LOADING	3496.54	3507.148
2181	e2	4	BUSY	3507.148	3563.882
2182	e2	4	UNLOADING	3563.882	3573.907
2183	e2	4	TRANSPORTING	3573.907	3584.358
2184	e2	4	SETUP	3584.358	3596.763
2185	e2	4	LOADING	3596.763	3607.227
2186	e2	4	BUSY	3607.227	3663.202
2187	e2	4	UNLOADING	3663.202	3673.878
2188	e2	4	TRANSPORTING	3673.878	3684.594
2189	e2	4	SETUP	3684.594	3697.708
2190	e2	4	LOADING	3697.708	3708.298
2191	e2	4	BUSY	3708.298	3718.942
2192	e2	4	UNLOADING	3718.942	3729.053
2193	e2	4	TRANSPORTING	3729.053	3739.827
2194	e2	4	SETUP	3739.827	3752.942
2195	e2	4	LOADING	3752.942	3763.823
2196	e2	4	BUSY	3763.823	3774.453
2197	e2	4	UNLOADING	3774.453	3785.382
2198	e2	4	TRANSPORTING	3785.382	3795.579
2199	e2	4	SETUP	3795.579	3808.694
2200	e2	4	LOADING	3808.694	3818.852
2201	e2	4	BUSY	3818.852	3828.894
2202	e2	4	UNLOADING	3828.894	3839.272
2203	e2	4	TRANSPORTING	3839.272	3850.059
2204	e2	4	SETUP	3850.059	3862.191
2205	e2	4	LOADING	3862.191	3872.953
2206	e2	4	BUSY	3872.953	3928.119
2207	e2	4	UNLOADING	3928.119	3938.435
2208	e2	4	TRANSPORTING	3938.435	3949.102
2209	e2	4	SETUP	3949.102	3961.235
2210	e2	4	LOADING	3961.235	3971.635
2211	e2	4	BUSY	3971.635	4030.726
2212	e2	4	UNLOADING	4030.726	4041.091
2213	e2	4	TRANSPORTING	4041.091	4051.855
2214	e2	4	SETUP	4051.855	4064.47
2215	e2	4	LOADING	4064.47	4074.949
2216	e2	4	BUSY	4074.949	4085.08
2217	e2	4	UNLOADING	4085.08	4095.112
2218	e2	4	TRANSPORTING	4095.112	4105.556
2219	e2	4	SETUP	4105.556	4110.916
2220	e2	4	LOADING	4110.916	4121.694
2221	e2	4	BUSY	4121.694	4131.982
2222	e2	4	UNLOADING	4131.982	4142.763
2223	e2	4	TRANSPORTING	4142.763	4153.73
2224	e2	4	SETUP	4153.73	4159.089
2225	e2	4	LOADING	4159.089	4169.328
2226	e2	4	BUSY	4169.328	4179.774
2227	e2	4	UNLOADING	4179.774	4189.904
2228	e2	4	TRANSPORTING	4189.904	4200.138
2229	e2	4	SETUP	4200.138	4212.825
2230	e2	4	LOADING	4212.825	4223.381
2231	e2	4	BUSY	4223.381	4279.757
2232	e2	4	UNLOADING	4279.757	4290.678
2233	e2	4	TRANSPORTING	4290.678	4301.402
2234	e2	4	SETUP	4301.402	4306.523
2235	e2	4	LOADING	4306.523	4316.698
2236	e2	4	BUSY	4316.698	4374.145
2237	e2	4	UNLOADING	4374.145	4384.974
2238	e2	4	TRANSPORTING	4384.974	4395.576
2239	e2	4	SETUP	4395.576	4400.697
2240	e2	4	LOADING	4400.697	4411.001
2241	e2	4	BUSY	4411.001	4466.361
2242	e2	4	UNLOADING	4466.361	4477.299
2243	e2	4	TRANSPORTING	4477.299	4487.565
2244	e2	4	SETUP	4487.565	4499.93
2245	e2	4	LOADING	4499.93	4510.302
2246	e2	4	BUSY	4510.302	4521.159
2247	e2	4	UNLOADING	4521.159	4531.966
2248	e2	4	TRANSPORTING	4531.966	4542.355
2249	e2	4	SETUP	4542.355	4554.719
2250	e2	4	LOADING	4554.719	4564.752
2251	e2	4	BUSY	4564.752	4575.422
2252	e2	4	UNLOADING	4575.422	4585.496
2253	e2	4	TRANSPORTING	4585.496	4596.105
2254	e2	4	SETUP	4596.105	4608.47
2255	e2	4	LOADING	4608.47	4618.499
2256	e2	4	BUSY	4618.499	4629.208
2257	e2	4	UNLOADING	4629.208	4639.485
2258	e2	4	TRANSPORTING	4639.485	4649.601
2259	e2	4	SETUP	4649.601	4662.02
2260	e2	4	LOADING	4662.02	4672.248
2261	e2	4	BUSY	4672.248	4728.17
2262	e2	4	UNLOADING	4728.17	4738.765
2263	e2	4	TRANSPORTING	4738.765	4749.574
2264	e2	4	SETUP	4749.574	4754.749
2265	e2	4	LOADING	4754.749	4764.802
2266	e2	4	BUSY	4764.802	4823.136
2267	e2	4	UNLOADING	4823.136	4833.818
2268	e2	4	TRANSPORTING	4833.818	4844.401
2269	e2	4	SETUP	4844.401	4849.576
2270	e2	4	LOADING	4849.576	4860.522
2271	e2	4	BUSY	4860.522	4919.297
2272	e2	4	UNLOADING	4919.297	4929.522
2273	e2	4	TRANSPORTING	4929.522	4939.966
2274	e2	4	SETUP	4939.966	4952.002
2275	e2	4	LOADING	4952.002	4962.661
2276	e2	4	BUSY	4962.661	4972.977
2277	e2	4	UNLOADING	4972.977	4983.793
2278	e2	4	TRANSPORTING	4983.793	4993.948
2279	e2	4	SETUP	4993.948	4999.108
2280	e2	4	LOADING	4999.108	5009.658
2281	e2	4	BUSY	5009.658	5020.18
2282	e2	4	UNLOADING	5020.18	5030.495
2283	e2	4	TRANSPORTING	5030.495	5041.192
2284	e2	4	SETUP	5041.192	5046.351
2285	e2	4	LOADING	5046.351	5057.31
2286	e2	4	BUSY	5057.31	5067.44
2287	e2	4	UNLOADING	5067.44	5077.463
2288	e2	4	TRANSPORTING	5077.463	5087.548
2289	e2	4	SETUP	5087.548	5098.018
2290	e2	4	LOADING	5098.018	5108.838
2291	e2	4	BUSY	5108.838	5169.168
2292	e2	4	UNLOADING	5169.168	5179.518
2293	e2	4	TRANSPORTING	5179.518	5189.791
2294	e2	4	SETUP	5189.791	5200.261
2295	e2	4	LOADING	5200.261	5211.055
2296	e2	4	BUSY	5211.055	5266.607
2297	e2	4	UNLOADING	5266.607	5277.426
2298	e2	4	TRANSPORTING	5277.426	5288.174
2299	e2	4	SETUP	5288.174	5298.644
2300	e2	4	LOADING	5298.644	5308.751
2301	e2	4	BUSY	5308.751	5367.964
2302	e2	4	UNLOADING	5367.964	5378.173
2303	e2	4	TRANSPORTING	5378.173	5389.118
2304	e2	4	SETUP	5389.118	5402.015
2305	e2	4	LOADING	5402.015	5412.651
2306	e2	4	BUSY	5412.651	5423.589
2307	e2	4	UNLOADING	5423.589	5433.683
2308	e2	4	TRANSPORTING	5433.683	5444.643
2309	e2	4	SETUP	5444.643	5449.75
2310	e2	4	LOADING	5449.75	5460.584
2311	e2	4	BUSY	5460.584	5470.84
2312	e2	4	UNLOADING	5470.84	5481.48
2313	e2	4	TRANSPORTING	5481.48	5492.197
2314	e2	4	SETUP	5492.197	5497.304
2315	e2	4	LOADING	5497.304	5507.766
2316	e2	4	BUSY	5507.766	5517.885
2317	e2	4	UNLOADING	5517.885	5528.396
2318	e2	4	TRANSPORTING	5528.396	5539.139
2319	e2	4	SETUP	5539.139	5551.811
2320	e2	4	LOADING	5551.811	5562.179
2321	e2	4	BUSY	5562.179	5622.031
2322	e2	4	UNLOADING	5622.031	5632.911
2323	e2	4	TRANSPORTING	5632.911	5642.971
2324	e2	4	SETUP	5642.971	5655.643
2325	e2	4	LOADING	5655.643	5665.872
2326	e2	4	BUSY	5665.872	5722.097
2327	e2	4	UNLOADING	5722.097	5732.742
2328	e2	4	TRANSPORTING	5732.742	5743.035
2329	e2	4	SETUP	5743.035	5748.308
2330	e2	4	LOADING	5748.308	5759.009
2331	e2	4	BUSY	5759.009	5815.016
2332	e2	4	UNLOADING	5815.016	5825.363
2333	e2	4	TRANSPORTING	5825.363	5835.403
2334	e2	4	SETUP	5835.403	5848.359
2335	e2	4	LOADING	5848.359	5859.067
2336	e2	4	BUSY	5859.067	5869.533
2337	e2	4	UNLOADING	5869.533	5880.337
2338	e2	4	TRANSPORTING	5880.337	5890.419
2339	e2	4	SETUP	5890.419	5903.375
2340	e2	4	LOADING	5903.375	5914.336
2341	e2	4	BUSY	5914.336	5924.574
2342	e2	4	UNLOADING	5924.574	5935.027
2343	e2	4	TRANSPORTING	5935.027	5945.508
2344	e2	4	SETUP	5945.508	5958.464
2345	e2	4	LOADING	5958.464	5968.573
2346	e2	4	BUSY	5968.573	5979.466
2347	e2	4	UNLOADING	5979.466	5990.331
2348	e2	4	TRANSPORTING	5990.331	6001.13
2349	e2	4	SETUP	6001.13	6011.26
2350	e2	4	LOADING	6011.26	6022.152
2351	e2	4	BUSY	6022.152	6079.527
2352	e2	4	UNLOADING	6079.527	6089.657
2353	e2	4	TRANSPORTING	6089.657	6100.327
2354	e2	4	SETUP	6100.327	6110.457
2355	e2	4	LOADING	6110.457	6121.011
2356	e2	4	BUSY	6121.011	6181.053
2357	e2	4	UNLOADING	6181.053	6191.434
2358	e2	4	TRANSPORTING	6191.434	6201.606
2359	e2	4	SETUP	6201.606	6211.736
2360	e2	4	LOADING	6211.736	6222.215
2361	e2	4	BUSY	6222.215	6282.029
2362	e2	4	UNLOADING	6282.029	6292.441
2363	e2	4	TRANSPORTING	6292.441	6302.97
2364	e2	4	SETUP	6302.97	6313.131
2365	e2	4	LOADING	6313.131	6323.378
2366	e2	4	BUSY	6323.378	6334.23
2367	e2	4	UNLOADING	6334.23	6344.279
2368	e2	4	TRANSPORTING	6344.279	6355.169
2369	e2	4	SETUP	6355.169	6365.33
2370	e2	4	LOADING	6365.33	6375.942
2371	e2	4	BUSY	6375.942	6386.232
2372	e2	4	UNLOADING	6386.232	6396.313
2373	e2	4	TRANSPORTING	6396.313	6407.085
2374	e2	4	SETUP	6407.085	6412.386
2375	e2	4	LOADING	6412.386	6422.753
2376	e2	4	BUSY	6422.753	6433.385
2377	e2	4	UNLOADING	6433.385	6444.27
2378	e2	4	TRANSPORTING	6444.27	6454.927
2379	e2	4	SETUP	6454.927	6467.009
2380	e2	4	LOADING	6467.009	6477.611
2381	e2	4	BUSY	6477.611	6535.648
2382	e2	4	UNLOADING	6535.648	6546.179
2383	e2	4	TRANSPORTING	6546.179	6557.092
2384	e2	4	SETUP	6557.092	6569.173
2385	e2	4	LOADING	6569.173	6580.108
2386	e2	4	BUSY	6580.108	6636.061
2387	e2	4	UNLOADING	6636.061	6646.227
2388	e2	4	TRANSPORTING	6646.227	6657.149
2389	e2	4	SETUP	6657.149	6669.231
2390	e2	4	LOADING	6669.231	6679.967
2391	e2	4	BUSY	6679.967	6739.472
2392	e2	4	UNLOADING	6739.472	6750.054
2393	e2	4	TRANSPORTING	6750.054	6760.501
2394	e2	4	SETUP	6760.501	6770.967
2395	e2	4	LOADING	6770.967	6781.636
2396	e2	4	BUSY	6781.636	6791.948
2397	e2	4	UNLOADING	6791.948	6802.837
2398	e2	4	TRANSPORTING	6802.837	6813.558
2399	e2	4	SETUP	6813.558	6824.024
2400	e2	4	LOADING	6824.024	6834.545
2401	e2	4	BUSY	6834.545	6845.512
2402	e2	4	UNLOADING	6845.512	6856.261
2403	e2	4	TRANSPORTING	6856.261	6867.002
2404	e2	4	SETUP	6867.002	6877.467
2405	e2	4	LOADING	6877.467	6888
2406	e2	4	BUSY	6888	6898.268
2407	e2	4	UNLOADING	6898.268	6909.014
2408	e2	4	TRANSPORTING	6909.014	6919.708
2409	e2	4	IDLE	6919.708	7159.835
2410	e2	4	SETUP	7159.835	7170.3
2411	e2	4	LOADING	7170.3	7180.82
2412	e2	4	BUSY	7180.82	7191.631
2413	e2	4	UNLOADING	7191.631	7202.161
2414	e2	4	TRANSPORTING	7202.161	7212.882
2415	e2	4	SETUP	7212.882	7223.347
2416	e2	4	LOADING	7223.347	7233.976
2417	e2	4	BUSY	7233.976	7244.688
2418	e2	4	UNLOADING	7244.688	7255.046
2419	e2	4	TRANSPORTING	7255.046	7265.977
2420	e2	4	SETUP	7265.977	7276.442
2421	e2	4	LOADING	7276.442	7286.836
2422	e2	4	BUSY	7286.836	7297.802
2423	e2	4	UNLOADING	7297.802	7308.119
2424	e2	4	TRANSPORTING	7308.119	7318.611
2425	a1	5	IDLE	0	8
2426	a1	5	LOADING	8	29.462
2427	a1	5	BUSY	29.462	263.689
2428	a1	5	UNLOADING	263.689	307.448
2429	a1	5	TRANSPORTING	307.448	309.507
2430	a1	5	LOADING	309.507	329.82
2431	a1	5	BUSY	329.82	563.33
2432	a1	5	UNLOADING	563.33	606.306
2433	a1	5	TRANSPORTING	606.306	608.347
2434	a1	5	LOADING	608.347	628.703
2435	a1	5	BUSY	628.703	865.862
2436	a1	5	UNLOADING	865.862	906.794
2437	a1	5	TRANSPORTING	906.794	908.818
2438	a1	5	LOADING	908.818	929.745
2439	a1	5	BUSY	929.745	1196.047
2440	a1	5	UNLOADING	1196.047	1238.078
2441	a1	5	TRANSPORTING	1238.078	1240.27
2442	a1	5	LOADING	1240.27	1261.446
2443	a1	5	BUSY	1261.446	1534.27
2444	a1	5	UNLOADING	1534.27	1578.203
2445	a1	5	TRANSPORTING	1578.203	1580.205
2446	a1	5	LOADING	1580.205	1601.651
2447	a1	5	BUSY	1601.651	1881.822
2448	a1	5	UNLOADING	1881.822	1924.29
2449	a1	5	TRANSPORTING	1924.29	1926.409
2450	a1	5	LOADING	1926.409	1947.617
2451	a1	5	BUSY	1947.617	2191.733
2452	a1	5	UNLOADING	2191.733	2233.426
2453	a1	5	TRANSPORTING	2233.426	2235.435
2454	a1	5	LOADING	2235.435	2256.963
2455	a1	5	BUSY	2256.963	2537.442
2456	a1	5	UNLOADING	2537.442	2581.071
2457	a1	5	TRANSPORTING	2581.071	2583.193
2458	a1	5	LOADING	2583.193	2604.12
2459	a1	5	BUSY	2604.12	2876.361
2460	a1	5	UNLOADING	2876.361	2918.937
2461	a1	5	TRANSPORTING	2918.937	2921.064
2462	a1	5	LOADING	2921.064	2941.148
2463	a1	5	BUSY	2941.148	3174.667
2464	a1	5	UNLOADING	3174.667	3215.933
2465	a1	5	TRANSPORTING	3215.933	3218.006
2466	a1	5	IDLE	3218.006	3420.714
2467	a1	5	LOADING	3420.714	3440.977
2468	a1	5	BUSY	3440.977	3707.31
2469	a1	5	UNLOADING	3707.31	3750.436
2470	a1	5	TRANSPORTING	3750.436	3752.462
2471	a1	5	LOADING	3752.462	3772.962
2472	a1	5	BUSY	3772.962	4046.418
2473	a1	5	UNLOADING	4046.418	4089.737
2474	a1	5	TRANSPORTING	4089.737	4091.924
2475	a1	5	IDLE	4091.924	7391.519
2476	b1	5	IDLE	0	24
2477	b1	5	LOADING	24	45.462
2478	b1	5	BUSY	45.462	279.689
2479	b1	5	UNLOADING	279.689	323.448
2480	b1	5	TRANSPORTING	323.448	325.507
2481	b1	5	LOADING	325.507	345.82
2482	b1	5	BUSY	345.82	579.33
2483	b1	5	UNLOADING	579.33	622.306
2484	b1	5	TRANSPORTING	622.306	624.347
2485	b1	5	LOADING	624.347	644.703
2486	b1	5	BUSY	644.703	881.862
2487	b1	5	UNLOADING	881.862	922.794
2488	b1	5	TRANSPORTING	922.794	924.818
2489	b1	5	LOADING	924.818	945.745
2490	b1	5	BUSY	945.745	1212.047
2491	b1	5	UNLOADING	1212.047	1254.078
2492	b1	5	TRANSPORTING	1254.078	1256.27
2493	b1	5	LOADING	1256.27	1277.446
2494	b1	5	BUSY	1277.446	1550.27
2495	b1	5	UNLOADING	1550.27	1594.203
2496	b1	5	TRANSPORTING	1594.203	1596.205
2497	b1	5	LOADING	1596.205	1617.651
2498	b1	5	BUSY	1617.651	1854.115
2499	b1	5	UNLOADING	1854.115	1896.583
2500	b1	5	TRANSPORTING	1896.583	1898.701
2501	b1	5	LOADING	1898.701	1919.909
2502	b1	5	BUSY	1919.909	2164.026
2503	b1	5	UNLOADING	2164.026	2205.719
2504	b1	5	TRANSPORTING	2205.719	2207.728
2505	b1	5	LOADING	2207.728	2229.255
2506	b1	5	BUSY	2229.255	2509.734
2507	b1	5	UNLOADING	2509.734	2553.364
2508	b1	5	TRANSPORTING	2553.364	2555.485
2509	b1	5	LOADING	2555.485	2576.413
2510	b1	5	BUSY	2576.413	2848.654
2511	b1	5	UNLOADING	2848.654	2891.23
2512	b1	5	TRANSPORTING	2891.23	2893.356
2513	b1	5	LOADING	2893.356	2913.44
2514	b1	5	BUSY	2913.44	3146.959
2515	b1	5	UNLOADING	3146.959	3188.226
2516	b1	5	TRANSPORTING	3188.226	3190.299
2517	b1	5	LOADING	3190.299	3210.561
2518	b1	5	BUSY	3210.561	3436.277
2519	b1	5	UNLOADING	3436.277	3479.402
2520	b1	5	TRANSPORTING	3479.402	3481.428
2521	b1	5	IDLE	3481.428	3508.861
2522	b1	5	LOADING	3508.861	3529.362
2523	b1	5	BUSY	3529.362	3802.817
2524	b1	5	UNLOADING	3802.817	3846.136
2525	b1	5	TRANSPORTING	3846.136	3848.324
2526	b1	5	IDLE	3848.324	7391.519
2527	c1	5	IDLE	0	309.507
2528	c1	5	LOADING	309.507	325.603
2529	c1	5	BUSY	325.603	356.833
2530	c1	5	UNLOADING	356.833	372.145
2531	c1	5	TRANSPORTING	372.145	374.212
2532	c1	5	IDLE	374.212	474.715
2533	c1	5	LOADING	474.715	491.167
2534	c1	5	BUSY	491.167	521.185
2535	c1	5	UNLOADING	521.185	537.631
2536	c1	5	TRANSPORTING	537.631	539.819
2537	c1	5	IDLE	539.819	572.031
2538	c1	5	LOADING	572.031	588.452
2539	c1	5	BUSY	588.452	621.263
2540	c1	5	UNLOADING	621.263	636.859
2541	c1	5	TRANSPORTING	636.859	638.928
2542	c1	5	LOADING	638.928	654.369
2543	c1	5	BUSY	654.369	685.889
2544	c1	5	UNLOADING	685.889	701.063
2545	c1	5	TRANSPORTING	701.063	703.217
2546	c1	5	IDLE	703.217	767.59
2547	c1	5	LOADING	767.59	783.58
2548	c1	5	BUSY	783.58	814.05
2549	c1	5	UNLOADING	814.05	829.618
2550	c1	5	TRANSPORTING	829.618	831.646
2551	c1	5	IDLE	831.646	855.142
2552	c1	5	LOADING	855.142	871.184
2553	c1	5	BUSY	871.184	903.6
2554	c1	5	UNLOADING	903.6	918.608
2555	c1	5	TRANSPORTING	918.608	920.712
2556	c1	5	IDLE	920.712	924.818
2557	c1	5	LOADING	924.818	940.934
2558	c1	5	BUSY	940.934	971.36
2559	c1	5	UNLOADING	971.36	987.083
2560	c1	5	TRANSPORTING	987.083	989.192
2561	c1	5	IDLE	989.192	1069.887
2562	c1	5	LOADING	1069.887	1085.752
2563	c1	5	BUSY	1085.752	1116.367
2564	c1	5	UNLOADING	1116.367	1132.302
2565	c1	5	TRANSPORTING	1132.302	1134.339
2566	c1	5	IDLE	1134.339	1159.145
2567	c1	5	LOADING	1159.145	1174.161
2568	c1	5	BUSY	1174.161	1204.645
2569	c1	5	UNLOADING	1204.645	1219.912
2570	c1	5	TRANSPORTING	1219.912	1222.02
2571	c1	5	IDLE	1222.02	1898.701
2572	c1	5	LOADING	1898.701	1915.162
2573	c1	5	BUSY	1915.162	1945.898
2574	c1	5	UNLOADING	1945.898	1961.49
2575	c1	5	TRANSPORTING	1961.49	1963.533
2576	c1	5	IDLE	1963.533	2078.21
2577	c1	5	LOADING	2078.21	2093.858
2578	c1	5	BUSY	2093.858	2124.557
2579	c1	5	UNLOADING	2124.557	2140.892
2580	c1	5	TRANSPORTING	2140.892	2142.9
2581	c1	5	IDLE	2142.9	2207.728
2582	c1	5	LOADING	2207.728	2223.616
2583	c1	5	BUSY	2223.616	2255.582
2584	c1	5	UNLOADING	2255.582	2270.761
2585	c1	5	TRANSPORTING	2270.761	2272.892
2586	c1	5	IDLE	2272.892	2369.002
2587	c1	5	LOADING	2369.002	2385.478
2588	c1	5	BUSY	2385.478	2416.098
2589	c1	5	UNLOADING	2416.098	2431.66
2590	c1	5	TRANSPORTING	2431.66	2433.753
2591	c1	5	IDLE	2433.753	2459.743
2592	c1	5	LOADING	2459.743	2475.244
2593	c1	5	BUSY	2475.244	2506.573
2594	c1	5	UNLOADING	2506.573	2522.33
2595	c1	5	TRANSPORTING	2522.33	2524.529
2596	c1	5	IDLE	2524.529	3190.299
2597	c1	5	LOADING	3190.299	3206.245
2598	c1	5	BUSY	3206.245	3238.973
2599	c1	5	UNLOADING	3238.973	3254.735
2600	c1	5	TRANSPORTING	3254.735	3256.833
2601	c1	5	IDLE	3256.833	3355.878
2602	c1	5	LOADING	3355.878	3371.522
2603	c1	5	BUSY	3371.522	3402.446
2604	c1	5	UNLOADING	3402.446	3418.522
2605	c1	5	TRANSPORTING	3418.522	3420.714
2606	c1	5	IDLE	3420.714	3445.094
2607	c1	5	LOADING	3445.094	3460.408
2608	c1	5	BUSY	3460.408	3490.926
2609	c1	5	UNLOADING	3490.926	3506.75
2610	c1	5	TRANSPORTING	3506.75	3508.861
2611	c1	5	IDLE	3508.861	3638.278
2612	c1	5	LOADING	3638.278	3654.16
2613	c1	5	BUSY	3654.16	3686.528
2614	c1	5	UNLOADING	3686.528	3702.576
2615	c1	5	TRANSPORTING	3702.576	3704.617
2616	c1	5	IDLE	3704.617	7391.519
2617	d1	5	IDLE	0	325.507
2618	d1	5	LOADING	325.507	341.603
2619	d1	5	BUSY	341.603	372.833
2620	d1	5	UNLOADING	372.833	388.145
2621	d1	5	TRANSPORTING	388.145	390.212
2622	d1	5	IDLE	390.212	608.347
2623	d1	5	LOADING	608.347	624.798
2624	d1	5	BUSY	624.798	654.817
2625	d1	5	UNLOADING	654.817	671.262
2626	d1	5	TRANSPORTING	671.262	673.45
2627	d1	5	IDLE	673.45	908.818
2628	d1	5	LOADING	908.818	925.239
2629	d1	5	BUSY	925.239	958.05
2630	d1	5	UNLOADING	958.05	973.646
2631	d1	5	TRANSPORTING	973.646	975.716
2632	d1	5	IDLE	975.716	2235.435
2633	d1	5	LOADING	2235.435	2250.876
2634	d1	5	BUSY	2250.876	2282.396
2635	d1	5	UNLOADING	2282.396	2297.57
2636	d1	5	TRANSPORTING	2297.57	2299.724
2637	d1	5	IDLE	2299.724	3218.006
2638	d1	5	LOADING	3218.006	3233.996
2639	d1	5	BUSY	3233.996	3264.467
2640	d1	5	UNLOADING	3264.467	3280.034
2641	d1	5	TRANSPORTING	3280.034	3282.062
2642	d1	5	IDLE	3282.062	3481.428
2643	d1	5	LOADING	3481.428	3497.471
2644	d1	5	BUSY	3497.471	3529.886
2645	d1	5	UNLOADING	3529.886	3544.894
2646	d1	5	TRANSPORTING	3544.894	3546.998
2647	d1	5	IDLE	3546.998	7391.519
2648	e1	5	IDLE	0	374.212
2649	e1	5	SETUP	374.212	386.704
2650	e1	5	LOADING	386.704	396.911
2651	e1	5	BUSY	396.911	453.741
2652	e1	5	UNLOADING	453.741	464.709
2653	e1	5	TRANSPORTING	464.709	474.715
2654	e1	5	SETUP	474.715	480.185
2655	e1	5	LOADING	480.185	491.132
2656	e1	5	BUSY	491.132	551.286
2657	e1	5	UNLOADING	551.286	561.683
2658	e1	5	TRANSPORTING	561.683	572.031
2659	e1	5	IDLE	572.031	673.45
2660	e1	5	LOADING	673.45	683.744
2661	e1	5	BUSY	683.744	741.53
2662	e1	5	UNLOADING	741.53	751.646
2663	e1	5	TRANSPORTING	751.646	762.417
2664	e1	5	SETUP	762.417	767.495
2665	e1	5	LOADING	767.495	777.873
2666	e1	5	BUSY	777.873	833.642
2667	e1	5	UNLOADING	833.642	844.337
2668	e1	5	TRANSPORTING	844.337	855.142
2669	e1	5	IDLE	855.142	975.716
2670	e1	5	LOADING	975.716	985.721
2671	e1	5	BUSY	985.721	1043.598
2672	e1	5	UNLOADING	1043.598	1054.342
2673	e1	5	TRANSPORTING	1054.342	1064.484
2674	e1	5	LOADING	1064.484	1074.966
2675	e1	5	BUSY	1074.966	1132.961
2676	e1	5	UNLOADING	1132.961	1143.538
2677	e1	5	TRANSPORTING	1143.538	1153.743
2678	e1	5	IDLE	1153.743	1240.27
2679	e1	5	SETUP	1240.27	1250.455
2680	e1	5	LOADING	1250.455	1260.466
2681	e1	5	BUSY	1260.466	1270.627
2682	e1	5	UNLOADING	1270.627	1280.805
2683	e1	5	TRANSPORTING	1280.805	1291.345
2684	e1	5	SETUP	1291.345	1296.468
2685	e1	5	LOADING	1296.468	1306.862
2686	e1	5	BUSY	1306.862	1317.08
2687	e1	5	UNLOADING	1317.08	1327.512
2688	e1	5	TRANSPORTING	1327.512	1337.745
2689	e1	5	IDLE	1337.745	1580.205
2690	e1	5	SETUP	1580.205	1585.224
2691	e1	5	LOADING	1585.224	1595.816
2692	e1	5	BUSY	1595.816	1606.471
2693	e1	5	UNLOADING	1606.471	1616.591
2694	e1	5	TRANSPORTING	1616.591	1627.244
2695	e1	5	SETUP	1627.244	1632.347
2696	e1	5	LOADING	1632.347	1642.722
2697	e1	5	BUSY	1642.722	1653.185
2698	e1	5	UNLOADING	1653.185	1663.519
2699	e1	5	TRANSPORTING	1663.519	1673.962
2700	e1	5	IDLE	1673.962	1926.409
2701	e1	5	SETUP	1926.409	1931.908
2702	e1	5	LOADING	1931.908	1942.538
2703	e1	5	BUSY	1942.538	1953.448
2704	e1	5	UNLOADING	1953.448	1963.956
2705	e1	5	TRANSPORTING	1963.956	1974.447
2706	e1	5	SETUP	1974.447	1986.817
2707	e1	5	LOADING	1986.817	1997.534
2708	e1	5	BUSY	1997.534	2057.827
2709	e1	5	UNLOADING	2057.827	2068.037
2710	e1	5	TRANSPORTING	2068.037	2078.21
2711	e1	5	IDLE	2078.21	2272.892
2712	e1	5	LOADING	2272.892	2283.441
2713	e1	5	BUSY	2283.441	2341.496
2714	e1	5	UNLOADING	2341.496	2352.084
2715	e1	5	TRANSPORTING	2352.084	2362.873
2716	e1	5	LOADING	2362.873	2373.572
2717	e1	5	BUSY	2373.572	2429.698
2718	e1	5	UNLOADING	2429.698	2439.952
2719	e1	5	TRANSPORTING	2439.952	2450.73
2720	e1	5	IDLE	2450.73	2555.485
2721	e1	5	SETUP	2555.485	2568.665
2722	e1	5	LOADING	2568.665	2579.468
2723	e1	5	BUSY	2579.468	2590.305
2724	e1	5	UNLOADING	2590.305	2600.468
2725	e1	5	TRANSPORTING	2600.468	2611.105
2726	e1	5	SETUP	2611.105	2616.421
2727	e1	5	LOADING	2616.421	2626.629
2728	e1	5	BUSY	2626.629	2637.509
2729	e1	5	UNLOADING	2637.509	2648.216
2730	e1	5	TRANSPORTING	2648.216	2658.94
2731	e1	5	IDLE	2658.94	2893.356
2732	e1	5	LOADING	2893.356	2903.865
2733	e1	5	BUSY	2903.865	2914.853
2734	e1	5	UNLOADING	2914.853	2925.006
2735	e1	5	TRANSPORTING	2925.006	2935.716
2736	e1	5	LOADING	2935.716	2946.54
2737	e1	5	BUSY	2946.54	2956.664
2738	e1	5	UNLOADING	2956.664	2967.281
2739	e1	5	TRANSPORTING	2967.281	2977.763
2740	e1	5	IDLE	2977.763	3256.833
2741	e1	5	SETUP	3256.833	3267.45
2742	e1	5	LOADING	3267.45	3277.478
2743	e1	5	BUSY	3277.478	3335.731
2744	e1	5	UNLOADING	3335.731	3345.804
2745	e1	5	TRANSPORTING	3345.804	3355.878
2746	e1	5	LOADING	3355.878	3366.558
2747	e1	5	BUSY	3366.558	3423.098
2748	e1	5	UNLOADING	3423.098	3433.702
2749	e1	5	TRANSPORTING	3433.702	3444.552
2750	e1	5	IDLE	3444.552	3546.998
2751	e1	5	LOADING	3546.998	3557.352
2752	e1	5	BUSY	3557.352	3615.645
2753	e1	5	UNLOADING	3615.645	3625.937
2754	e1	5	TRANSPORTING	3625.937	3636.813
2755	e1	5	IDLE	3636.813	3752.462
2756	e1	5	SETUP	3752.462	3762.885
2757	e1	5	LOADING	3762.885	3773.261
2758	e1	5	BUSY	3773.261	3783.532
2759	e1	5	UNLOADING	3783.532	3794.262
2760	e1	5	TRANSPORTING	3794.262	3805.149
2761	e1	5	IDLE	3805.149	3848.324
2762	e1	5	LOADING	3848.324	3858.367
2763	e1	5	BUSY	3858.367	3868.825
2764	e1	5	UNLOADING	3868.825	3879.687
2765	e1	5	TRANSPORTING	3879.687	3890.589
2766	e1	5	IDLE	3890.589	4091.924
2767	e1	5	LOADING	4091.924	4101.987
2768	e1	5	BUSY	4101.987	4112.751
2769	e1	5	UNLOADING	4112.751	4123.178
2770	e1	5	TRANSPORTING	4123.178	4134.178
2771	e1	5	IDLE	4134.178	7391.519
2772	f1	5	IDLE	0	374.212
2773	f1	5	SETUP	374.212	386.704
2774	f1	5	LOADING	386.704	396.911
2775	f1	5	BUSY	396.911	453.741
2776	f1	5	UNLOADING	453.741	464.709
2777	f1	5	TRANSPORTING	464.709	474.715
2778	f1	5	SETUP	474.715	480.185
2779	f1	5	LOADING	480.185	491.132
2780	f1	5	BUSY	491.132	551.286
2781	f1	5	UNLOADING	551.286	561.683
2782	f1	5	TRANSPORTING	561.683	572.031
2783	f1	5	IDLE	572.031	673.45
2784	f1	5	LOADING	673.45	683.744
2785	f1	5	BUSY	683.744	741.53
2786	f1	5	UNLOADING	741.53	751.646
2787	f1	5	TRANSPORTING	751.646	762.417
2788	f1	5	LOADING	762.417	773.076
2789	f1	5	BUSY	773.076	828.939
2790	f1	5	UNLOADING	828.939	839.317
2791	f1	5	TRANSPORTING	839.317	849.457
2792	f1	5	IDLE	849.457	975.716
2793	f1	5	SETUP	975.716	981.118
2794	f1	5	LOADING	981.118	991.123
2795	f1	5	BUSY	991.123	1049.001
2796	f1	5	UNLOADING	1049.001	1059.745
2797	f1	5	TRANSPORTING	1059.745	1069.887
2798	f1	5	LOADING	1069.887	1080.368
2799	f1	5	BUSY	1080.368	1138.363
2800	f1	5	UNLOADING	1138.363	1148.941
2801	f1	5	TRANSPORTING	1148.941	1159.145
2802	f1	5	IDLE	1159.145	1240.27
2803	f1	5	SETUP	1240.27	1252.492
2804	f1	5	LOADING	1252.492	1262.503
2805	f1	5	BUSY	1262.503	1272.664
2806	f1	5	UNLOADING	1272.664	1282.842
2807	f1	5	TRANSPORTING	1282.842	1293.382
2808	f1	5	SETUP	1293.382	1298.505
2809	f1	5	LOADING	1298.505	1308.899
2810	f1	5	BUSY	1308.899	1319.117
2811	f1	5	UNLOADING	1319.117	1329.549
2812	f1	5	TRANSPORTING	1329.549	1339.782
2813	f1	5	IDLE	1339.782	1580.205
2814	f1	5	SETUP	1580.205	1585.224
2815	f1	5	LOADING	1585.224	1595.816
2816	f1	5	BUSY	1595.816	1606.471
2817	f1	5	UNLOADING	1606.471	1616.591
2818	f1	5	TRANSPORTING	1616.591	1627.244
2819	f1	5	SETUP	1627.244	1632.347
2820	f1	5	LOADING	1632.347	1642.722
2821	f1	5	BUSY	1642.722	1653.185
2822	f1	5	UNLOADING	1653.185	1663.519
2823	f1	5	TRANSPORTING	1663.519	1673.962
2824	f1	5	IDLE	1673.962	1926.409
2825	f1	5	SETUP	1926.409	1931.908
2826	f1	5	LOADING	1931.908	1942.538
2827	f1	5	BUSY	1942.538	1953.448
2828	f1	5	UNLOADING	1953.448	1963.956
2829	f1	5	TRANSPORTING	1963.956	1974.447
2830	f1	5	SETUP	1974.447	1984.755
2831	f1	5	LOADING	1984.755	1995.473
2832	f1	5	BUSY	1995.473	2055.766
2833	f1	5	UNLOADING	2055.766	2065.975
2834	f1	5	TRANSPORTING	2065.975	2076.148
2835	f1	5	IDLE	2076.148	2272.892
2836	f1	5	SETUP	2272.892	2278.17
2837	f1	5	LOADING	2278.17	2288.758
2838	f1	5	BUSY	2288.758	2348.098
2839	f1	5	UNLOADING	2348.098	2358.797
2840	f1	5	TRANSPORTING	2358.797	2369.002
2841	f1	5	LOADING	2369.002	2379.257
2842	f1	5	BUSY	2379.257	2438.535
2843	f1	5	UNLOADING	2438.535	2448.76
2844	f1	5	TRANSPORTING	2448.76	2459.743
2845	f1	5	IDLE	2459.743	2555.485
2846	f1	5	SETUP	2555.485	2568.489
2847	f1	5	LOADING	2568.489	2578.652
2848	f1	5	BUSY	2578.652	2589.289
2849	f1	5	UNLOADING	2589.289	2599.298
2850	f1	5	TRANSPORTING	2599.298	2609.929
2851	f1	5	SETUP	2609.929	2615.369
2852	f1	5	LOADING	2615.369	2626.076
2853	f1	5	BUSY	2626.076	2636.8
2854	f1	5	UNLOADING	2636.8	2647.309
2855	f1	5	TRANSPORTING	2647.309	2658.296
2856	f1	5	IDLE	2658.296	2893.356
2857	f1	5	LOADING	2893.356	2903.509
2858	f1	5	BUSY	2903.509	2914.22
2859	f1	5	UNLOADING	2914.22	2925.044
2860	f1	5	TRANSPORTING	2925.044	2935.167
2861	f1	5	LOADING	2935.167	2945.784
2862	f1	5	BUSY	2945.784	2956.266
2863	f1	5	UNLOADING	2956.266	2966.366
2864	f1	5	TRANSPORTING	2966.366	2976.983
2865	f1	5	IDLE	2976.983	3256.833
2866	f1	5	SETUP	3256.833	3267.425
2867	f1	5	LOADING	3267.425	3277.498
2868	f1	5	BUSY	3277.498	3332.905
2869	f1	5	UNLOADING	3332.905	3343.585
2870	f1	5	TRANSPORTING	3343.585	3353.865
2871	f1	5	LOADING	3353.865	3364.469
2872	f1	5	BUSY	3364.469	3424.142
2873	f1	5	UNLOADING	3424.142	3434.496
2874	f1	5	TRANSPORTING	3434.496	3445.094
2875	f1	5	IDLE	3445.094	3546.998
2876	f1	5	LOADING	3546.998	3557.291
2877	f1	5	BUSY	3557.291	3617.111
2878	f1	5	UNLOADING	3617.111	3627.855
2879	f1	5	TRANSPORTING	3627.855	3638.278
2880	f1	5	IDLE	3638.278	3752.462
2881	f1	5	SETUP	3752.462	3762.733
2882	f1	5	LOADING	3762.733	3773.463
2883	f1	5	BUSY	3773.463	3784.35
2884	f1	5	UNLOADING	3784.35	3794.393
2885	f1	5	TRANSPORTING	3794.393	3804.851
2886	f1	5	IDLE	3804.851	3848.324
2887	f1	5	LOADING	3848.324	3859.186
2888	f1	5	BUSY	3859.186	3870.088
2889	f1	5	UNLOADING	3870.088	3880.15
2890	f1	5	TRANSPORTING	3880.15	3890.914
2891	f1	5	IDLE	3890.914	4091.924
2892	f1	5	LOADING	4091.924	4102.352
2893	f1	5	BUSY	4102.352	4113.351
2894	f1	5	UNLOADING	4113.351	4123.413
2895	f1	5	TRANSPORTING	4123.413	4133.999
2896	f1	5	IDLE	4133.999	7391.519
2897	g1	5	IDLE	0	374.212
2898	g1	5	SETUP	374.212	386.704
2899	g1	5	LOADING	386.704	396.911
2900	g1	5	BUSY	396.911	453.741
2901	g1	5	UNLOADING	453.741	464.709
2902	g1	5	TRANSPORTING	464.709	474.715
2903	g1	5	LOADING	474.715	485.679
2904	g1	5	BUSY	485.679	545.848
2905	g1	5	UNLOADING	545.848	556.795
2906	g1	5	TRANSPORTING	556.795	567.732
2907	g1	5	IDLE	567.732	673.45
2908	g1	5	SETUP	673.45	678.624
2909	g1	5	LOADING	678.624	688.918
2910	g1	5	BUSY	688.918	746.704
2911	g1	5	UNLOADING	746.704	756.82
2912	g1	5	TRANSPORTING	756.82	767.59
2913	g1	5	LOADING	767.59	778.25
2914	g1	5	BUSY	778.25	834.112
2915	g1	5	UNLOADING	834.112	844.491
2916	g1	5	TRANSPORTING	844.491	854.63
2917	g1	5	IDLE	854.63	975.716
2918	g1	5	SETUP	975.716	981.118
2919	g1	5	LOADING	981.118	991.123
2920	g1	5	BUSY	991.123	1049.001
2921	g1	5	UNLOADING	1049.001	1059.745
2922	g1	5	TRANSPORTING	1059.745	1069.887
2923	g1	5	LOADING	1069.887	1080.368
2924	g1	5	BUSY	1080.368	1138.363
2925	g1	5	UNLOADING	1138.363	1148.941
2926	g1	5	TRANSPORTING	1148.941	1159.145
2927	g1	5	IDLE	1159.145	1240.27
2928	g1	5	SETUP	1240.27	1250.455
2929	g1	5	LOADING	1250.455	1260.466
2930	g1	5	BUSY	1260.466	1270.627
2931	g1	5	UNLOADING	1270.627	1280.805
2932	g1	5	TRANSPORTING	1280.805	1291.345
2933	g1	5	SETUP	1291.345	1296.468
2934	g1	5	LOADING	1296.468	1306.862
2935	g1	5	BUSY	1306.862	1317.08
2936	g1	5	UNLOADING	1317.08	1327.512
2937	g1	5	TRANSPORTING	1327.512	1337.745
2938	g1	5	IDLE	1337.745	1580.205
2939	g1	5	SETUP	1580.205	1585.224
2940	g1	5	LOADING	1585.224	1595.816
2941	g1	5	BUSY	1595.816	1606.471
2942	g1	5	UNLOADING	1606.471	1616.591
2943	g1	5	TRANSPORTING	1616.591	1627.244
2944	g1	5	SETUP	1627.244	1632.347
2945	g1	5	LOADING	1632.347	1642.722
2946	g1	5	BUSY	1642.722	1653.185
2947	g1	5	UNLOADING	1653.185	1663.519
2948	g1	5	TRANSPORTING	1663.519	1673.962
2949	g1	5	IDLE	1673.962	1926.409
2950	g1	5	SETUP	1926.409	1931.908
2951	g1	5	LOADING	1931.908	1942.538
2952	g1	5	BUSY	1942.538	1953.448
2953	g1	5	UNLOADING	1953.448	1963.956
2954	g1	5	TRANSPORTING	1963.956	1974.447
2955	g1	5	SETUP	1974.447	1986.817
2956	g1	5	LOADING	1986.817	1997.534
2957	g1	5	BUSY	1997.534	2057.827
2958	g1	5	UNLOADING	2057.827	2068.037
2959	g1	5	TRANSPORTING	2068.037	2078.21
2960	g1	5	IDLE	2078.21	2272.892
2961	g1	5	LOADING	2272.892	2283.441
2962	g1	5	BUSY	2283.441	2341.496
2963	g1	5	UNLOADING	2341.496	2352.084
2964	g1	5	TRANSPORTING	2352.084	2362.873
2965	g1	5	LOADING	2362.873	2373.572
2966	g1	5	BUSY	2373.572	2429.698
2967	g1	5	UNLOADING	2429.698	2439.952
2968	g1	5	TRANSPORTING	2439.952	2450.73
2969	g1	5	IDLE	2450.73	2555.485
2970	g1	5	SETUP	2555.485	2568.665
2971	g1	5	LOADING	2568.665	2579.468
2972	g1	5	BUSY	2579.468	2590.305
2973	g1	5	UNLOADING	2590.305	2600.468
2974	g1	5	TRANSPORTING	2600.468	2611.105
2975	g1	5	SETUP	2611.105	2616.421
2976	g1	5	LOADING	2616.421	2626.629
2977	g1	5	BUSY	2626.629	2637.509
2978	g1	5	UNLOADING	2637.509	2648.216
2979	g1	5	TRANSPORTING	2648.216	2658.94
2980	g1	5	IDLE	2658.94	2893.356
2981	g1	5	LOADING	2893.356	2903.865
2982	g1	5	BUSY	2903.865	2914.853
2983	g1	5	UNLOADING	2914.853	2925.006
2984	g1	5	TRANSPORTING	2925.006	2935.716
2985	g1	5	LOADING	2935.716	2946.54
2986	g1	5	BUSY	2946.54	2956.664
2987	g1	5	UNLOADING	2956.664	2967.281
2988	g1	5	TRANSPORTING	2967.281	2977.763
2989	g1	5	IDLE	2977.763	3256.833
2990	g1	5	SETUP	3256.833	3267.45
2991	g1	5	LOADING	3267.45	3277.478
2992	g1	5	BUSY	3277.478	3335.731
2993	g1	5	UNLOADING	3335.731	3345.804
2994	g1	5	TRANSPORTING	3345.804	3355.878
2995	g1	5	LOADING	3355.878	3366.558
2996	g1	5	BUSY	3366.558	3423.098
2997	g1	5	UNLOADING	3423.098	3433.702
2998	g1	5	TRANSPORTING	3433.702	3444.552
2999	g1	5	IDLE	3444.552	3546.998
3000	g1	5	LOADING	3546.998	3557.352
3001	g1	5	BUSY	3557.352	3615.645
3002	g1	5	UNLOADING	3615.645	3625.937
3003	g1	5	TRANSPORTING	3625.937	3636.813
3004	g1	5	IDLE	3636.813	3752.462
3005	g1	5	SETUP	3752.462	3762.885
3006	g1	5	LOADING	3762.885	3773.261
3007	g1	5	BUSY	3773.261	3783.532
3008	g1	5	UNLOADING	3783.532	3794.262
3009	g1	5	TRANSPORTING	3794.262	3805.149
3010	g1	5	IDLE	3805.149	3848.324
3011	g1	5	LOADING	3848.324	3858.367
3012	g1	5	BUSY	3858.367	3868.825
3013	g1	5	UNLOADING	3868.825	3879.687
3014	g1	5	TRANSPORTING	3879.687	3890.589
3015	g1	5	IDLE	3890.589	4091.924
3016	g1	5	LOADING	4091.924	4101.987
3017	g1	5	BUSY	4101.987	4112.751
3018	g1	5	UNLOADING	4112.751	4123.178
3019	g1	5	TRANSPORTING	4123.178	4134.178
3020	g1	5	IDLE	4134.178	7391.519
3021	a2	5	IDLE	0	1293.382
3022	a2	5	LOADING	1293.382	1314.844
3023	a2	5	BUSY	1314.844	1549.071
3024	a2	5	UNLOADING	1549.071	1592.83
3025	a2	5	TRANSPORTING	1592.83	1594.889
3026	a2	5	IDLE	1594.889	1627.244
3027	a2	5	LOADING	1627.244	1647.557
3028	a2	5	BUSY	1647.557	1881.067
3029	a2	5	UNLOADING	1881.067	1924.043
3030	a2	5	TRANSPORTING	1924.043	1926.084
3031	a2	5	IDLE	1926.084	1974.447
3032	a2	5	LOADING	1974.447	1994.803
3033	a2	5	BUSY	1994.803	2231.962
3034	a2	5	UNLOADING	2231.962	2272.895
3035	a2	5	TRANSPORTING	2272.895	2274.919
3036	a2	5	IDLE	2274.919	2311.453
3037	a2	5	LOADING	2311.453	2332.38
3038	a2	5	BUSY	2332.38	2598.682
3039	a2	5	UNLOADING	2598.682	2640.712
3040	a2	5	TRANSPORTING	2640.712	2642.905
3041	a2	5	IDLE	2642.905	2658.94
3042	a2	5	LOADING	2658.94	2680.115
3043	a2	5	BUSY	2680.115	2922.872
3044	a2	5	UNLOADING	2922.872	2966.804
3045	a2	5	TRANSPORTING	2966.804	2968.806
3046	a2	5	LOADING	2968.806	2990.253
3047	a2	5	BUSY	2990.253	3226.717
3048	a2	5	UNLOADING	3226.717	3269.184
3049	a2	5	TRANSPORTING	3269.184	3271.303
3050	a2	5	LOADING	3271.303	3292.511
3051	a2	5	BUSY	3292.511	3536.628
3052	a2	5	UNLOADING	3536.628	3578.32
3053	a2	5	TRANSPORTING	3578.32	3580.329
3054	a2	5	IDLE	3580.329	3671.399
3055	a2	5	LOADING	3671.399	3692.926
3056	a2	5	BUSY	3692.926	3973.406
3057	a2	5	UNLOADING	3973.406	4017.035
3058	a2	5	TRANSPORTING	4017.035	4019.156
3059	a2	5	LOADING	4019.156	4040.084
3060	a2	5	BUSY	4040.084	4269.072
3061	a2	5	UNLOADING	4269.072	4311.648
3062	a2	5	TRANSPORTING	4311.648	4313.774
3063	a2	5	LOADING	4313.774	4333.858
3064	a2	5	BUSY	4333.858	4608.917
3065	a2	5	UNLOADING	4608.917	4650.183
3066	a2	5	TRANSPORTING	4650.183	4652.256
3067	a2	5	IDLE	4652.256	5072.526
3068	a2	5	LOADING	5072.526	5092.789
3069	a2	5	BUSY	5092.789	5359.122
3070	a2	5	UNLOADING	5359.122	5402.248
3071	a2	5	TRANSPORTING	5402.248	5404.274
3072	a2	5	IDLE	5404.274	5528.445
3073	a2	5	LOADING	5528.445	5548.945
3074	a2	5	BUSY	5548.945	5822.401
3075	a2	5	UNLOADING	5822.401	5865.72
3076	a2	5	TRANSPORTING	5865.72	5867.907
3077	a2	5	IDLE	5867.907	5986.528
3078	a2	5	LOADING	5986.528	6008.242
3079	a2	5	BUSY	6008.242	6273.155
3080	a2	5	UNLOADING	6273.155	6315.591
3081	a2	5	TRANSPORTING	6315.591	6317.614
3082	a2	5	IDLE	6317.614	6444.166
3083	a2	5	LOADING	6444.166	6465.355
3084	a2	5	BUSY	6465.355	6733.486
3085	a2	5	UNLOADING	6733.486	6775.821
3086	a2	5	TRANSPORTING	6775.821	6777.909
3087	a2	5	IDLE	6777.909	6898.372
3088	a2	5	LOADING	6898.372	6920.003
3089	a2	5	BUSY	6920.003	7186.565
3090	a2	5	UNLOADING	7186.565	7229.349
3091	a2	5	TRANSPORTING	7229.349	7231.366
3092	a2	5	IDLE	7231.366	7391.519
3093	b2	5	IDLE	0	1339.782
3094	b2	5	LOADING	1339.782	1361.244
3095	b2	5	BUSY	1361.244	1595.471
3096	b2	5	UNLOADING	1595.471	1639.23
3097	b2	5	TRANSPORTING	1639.23	1641.289
3098	b2	5	IDLE	1641.289	1673.962
3099	b2	5	LOADING	1673.962	1694.275
3100	b2	5	BUSY	1694.275	1927.785
3101	b2	5	UNLOADING	1927.785	1970.761
3102	b2	5	TRANSPORTING	1970.761	1972.802
3103	b2	5	IDLE	1972.802	2031.635
3104	b2	5	LOADING	2031.635	2051.991
3105	b2	5	BUSY	2051.991	2331.824
3106	b2	5	UNLOADING	2331.824	2372.756
3107	b2	5	TRANSPORTING	2372.756	2374.78
3108	b2	5	IDLE	2374.78	2611.105
3109	b2	5	LOADING	2611.105	2632.032
3110	b2	5	BUSY	2632.032	2864.538
3111	b2	5	UNLOADING	2864.538	2906.569
3112	b2	5	TRANSPORTING	2906.569	2908.761
3113	b2	5	LOADING	2908.761	2929.937
3114	b2	5	BUSY	2929.937	3202.762
3115	b2	5	UNLOADING	3202.762	3246.694
3116	b2	5	TRANSPORTING	3246.694	3248.696
3117	b2	5	LOADING	3248.696	3270.143
3118	b2	5	BUSY	3270.143	3550.314
3119	b2	5	UNLOADING	3550.314	3592.781
3120	b2	5	TRANSPORTING	3592.781	3594.9
3121	b2	5	IDLE	3594.9	3805.149
3122	b2	5	LOADING	3805.149	3826.357
3123	b2	5	BUSY	3826.357	4070.473
3124	b2	5	UNLOADING	4070.473	4112.166
3125	b2	5	TRANSPORTING	4112.166	4114.175
3126	b2	5	IDLE	4114.175	4134.178
3127	b2	5	LOADING	4134.178	4155.705
3128	b2	5	BUSY	4155.705	4390.328
3129	b2	5	UNLOADING	4390.328	4433.958
3130	b2	5	TRANSPORTING	4433.958	4436.079
3131	b2	5	IDLE	4436.079	4604.489
3132	b2	5	LOADING	4604.489	4625.416
3133	b2	5	BUSY	4625.416	4897.658
3134	b2	5	UNLOADING	4897.658	4940.234
3135	b2	5	TRANSPORTING	4940.234	4942.36
3136	b2	5	IDLE	4942.36	7391.519
3137	c2	5	IDLE	0	1594.889
3138	c2	5	LOADING	1594.889	1610.985
3139	c2	5	BUSY	1610.985	1642.215
3140	c2	5	UNLOADING	1642.215	1657.527
3141	c2	5	TRANSPORTING	1657.527	1659.594
3142	c2	5	IDLE	1659.594	1926.084
3143	c2	5	LOADING	1926.084	1942.535
3144	c2	5	BUSY	1942.535	1972.554
3145	c2	5	UNLOADING	1972.554	1988.999
3146	c2	5	TRANSPORTING	1988.999	1991.187
3147	c2	5	LOADING	1991.187	2007.608
3148	c2	5	BUSY	2007.608	2040.419
3149	c2	5	UNLOADING	2040.419	2056.015
3150	c2	5	TRANSPORTING	2056.015	2058.084
3151	c2	5	IDLE	2058.084	2247.164
3152	c2	5	LOADING	2247.164	2262.606
3153	c2	5	BUSY	2262.606	2294.125
3154	c2	5	UNLOADING	2294.125	2309.299
3155	c2	5	TRANSPORTING	2309.299	2311.453
3156	c2	5	IDLE	2311.453	2695.116
3157	c2	5	LOADING	2695.116	2711.106
3158	c2	5	BUSY	2711.106	2741.576
3159	c2	5	UNLOADING	2741.576	2757.144
3160	c2	5	TRANSPORTING	2757.144	2759.172
3161	c2	5	IDLE	2759.172	2908.761
3162	c2	5	LOADING	2908.761	2924.804
3163	c2	5	BUSY	2924.804	2957.219
3164	c2	5	UNLOADING	2957.219	2972.227
3165	c2	5	TRANSPORTING	2972.227	2974.332
3166	c2	5	IDLE	2974.332	3157.921
3167	c2	5	LOADING	3157.921	3174.037
3168	c2	5	BUSY	3174.037	3204.463
3169	c2	5	UNLOADING	3204.463	3220.186
3170	c2	5	TRANSPORTING	3220.186	3222.295
3171	c2	5	IDLE	3222.295	3271.303
3172	c2	5	LOADING	3271.303	3287.168
3173	c2	5	BUSY	3287.168	3317.783
3174	c2	5	UNLOADING	3317.783	3333.718
3175	c2	5	TRANSPORTING	3333.718	3335.755
3176	c2	5	IDLE	3335.755	3580.329
3177	c2	5	LOADING	3580.329	3595.345
3178	c2	5	BUSY	3595.345	3625.828
3179	c2	5	UNLOADING	3625.828	3641.095
3180	c2	5	TRANSPORTING	3641.095	3643.204
3181	c2	5	IDLE	3643.204	4077.517
3182	c2	5	LOADING	4077.517	4093.978
3183	c2	5	BUSY	4093.978	4124.714
3184	c2	5	UNLOADING	4124.714	4140.306
3185	c2	5	TRANSPORTING	4140.306	4142.35
3186	c2	5	IDLE	4142.35	4313.774
3187	c2	5	LOADING	4313.774	4329.422
3188	c2	5	BUSY	4329.422	4360.121
3189	c2	5	UNLOADING	4360.121	4376.456
3190	c2	5	TRANSPORTING	4376.456	4378.464
3191	c2	5	IDLE	4378.464	4436.079
3192	c2	5	LOADING	4436.079	4451.968
3193	c2	5	BUSY	4451.968	4483.933
3194	c2	5	UNLOADING	4483.933	4499.113
3195	c2	5	TRANSPORTING	4499.113	4501.243
3196	c2	5	IDLE	4501.243	4539.737
3197	c2	5	LOADING	4539.737	4556.214
3198	c2	5	BUSY	4556.214	4586.834
3199	c2	5	UNLOADING	4586.834	4602.396
3200	c2	5	TRANSPORTING	4602.396	4604.489
3201	c2	5	IDLE	4604.489	5007.74
3202	c2	5	LOADING	5007.74	5023.241
3203	c2	5	BUSY	5023.241	5054.57
3204	c2	5	UNLOADING	5054.57	5070.326
3205	c2	5	TRANSPORTING	5070.326	5072.526
3206	c2	5	IDLE	5072.526	5461.91
3207	c2	5	LOADING	5461.91	5477.856
3208	c2	5	BUSY	5477.856	5510.585
3209	c2	5	UNLOADING	5510.585	5526.346
3210	c2	5	TRANSPORTING	5526.346	5528.445
3211	c2	5	IDLE	5528.445	5921.692
3212	c2	5	LOADING	5921.692	5937.335
3213	c2	5	BUSY	5937.335	5968.259
3214	c2	5	UNLOADING	5968.259	5984.335
3215	c2	5	TRANSPORTING	5984.335	5986.528
3216	c2	5	IDLE	5986.528	6380.399
3217	c2	5	LOADING	6380.399	6395.713
3218	c2	5	BUSY	6395.713	6426.231
3219	c2	5	UNLOADING	6426.231	6442.055
3220	c2	5	TRANSPORTING	6442.055	6444.166
3221	c2	5	IDLE	6444.166	6832.033
3222	c2	5	LOADING	6832.033	6847.915
3223	c2	5	BUSY	6847.915	6880.282
3224	c2	5	UNLOADING	6880.282	6896.331
3225	c2	5	TRANSPORTING	6896.331	6898.372
3226	c2	5	IDLE	6898.372	7391.519
3227	d2	5	IDLE	0	1641.289
3228	d2	5	LOADING	1641.289	1657.385
3229	d2	5	BUSY	1657.385	1688.615
3230	d2	5	UNLOADING	1688.615	1703.927
3231	d2	5	TRANSPORTING	1703.927	1705.994
3232	d2	5	IDLE	1705.994	1966.531
3233	d2	5	LOADING	1966.531	1982.983
3234	d2	5	BUSY	1982.983	2013.001
3235	d2	5	UNLOADING	2013.001	2029.447
3236	d2	5	TRANSPORTING	2029.447	2031.635
3237	d2	5	IDLE	2031.635	2274.919
3238	d2	5	LOADING	2274.919	2291.34
3239	d2	5	BUSY	2291.34	2324.151
3240	d2	5	UNLOADING	2324.151	2339.747
3241	d2	5	TRANSPORTING	2339.747	2341.816
3242	d2	5	IDLE	2341.816	2968.806
3243	d2	5	LOADING	2968.806	2984.247
3244	d2	5	BUSY	2984.247	3015.767
3245	d2	5	UNLOADING	3015.767	3030.941
3246	d2	5	TRANSPORTING	3030.941	3033.095
3247	d2	5	IDLE	3033.095	3607.343
3248	d2	5	LOADING	3607.343	3623.333
3249	d2	5	BUSY	3623.333	3653.804
3250	d2	5	UNLOADING	3653.804	3669.371
3251	d2	5	TRANSPORTING	3669.371	3671.399
3252	d2	5	IDLE	3671.399	4114.175
3253	d2	5	LOADING	4114.175	4130.218
3254	d2	5	BUSY	4130.218	4162.633
3255	d2	5	UNLOADING	4162.633	4177.641
3256	d2	5	TRANSPORTING	4177.641	4179.745
3257	d2	5	IDLE	4179.745	7391.519
3258	e2	5	IDLE	0	1659.594
3259	e2	5	SETUP	1659.594	1672.086
3260	e2	5	LOADING	1672.086	1682.293
3261	e2	5	BUSY	1682.293	1739.123
3262	e2	5	UNLOADING	1739.123	1750.091
3263	e2	5	TRANSPORTING	1750.091	1760.097
3264	e2	5	SETUP	1760.097	1772.589
3265	e2	5	LOADING	1772.589	1783.529
3266	e2	5	BUSY	1783.529	1843.739
3267	e2	5	UNLOADING	1843.739	1854.676
3268	e2	5	TRANSPORTING	1854.676	1865.073
3269	e2	5	SETUP	1865.073	1877.565
3270	e2	5	LOADING	1877.565	1887.859
3271	e2	5	BUSY	1887.859	1945.645
3272	e2	5	UNLOADING	1945.645	1955.761
3273	e2	5	TRANSPORTING	1955.761	1966.531
3274	e2	5	SETUP	1966.531	1971.61
3275	e2	5	LOADING	1971.61	1981.988
3276	e2	5	BUSY	1981.988	2037.757
3277	e2	5	UNLOADING	2037.757	2048.451
3278	e2	5	TRANSPORTING	2048.451	2059.257
3279	e2	5	SETUP	2059.257	2064.335
3280	e2	5	LOADING	2064.335	2074.858
3281	e2	5	BUSY	2074.858	2133.95
3282	e2	5	UNLOADING	2133.95	2144.092
3283	e2	5	TRANSPORTING	2144.092	2154.574
3284	e2	5	SETUP	2154.574	2159.652
3285	e2	5	LOADING	2159.652	2170.229
3286	e2	5	BUSY	2170.229	2226.356
3287	e2	5	UNLOADING	2226.356	2236.98
3288	e2	5	TRANSPORTING	2236.98	2247.164
3289	e2	5	SETUP	2247.164	2252.245
3290	e2	5	LOADING	2252.245	2262.423
3291	e2	5	BUSY	2262.423	2320.395
3292	e2	5	UNLOADING	2320.395	2331.369
3293	e2	5	TRANSPORTING	2331.369	2341.614
3294	e2	5	SETUP	2341.614	2346.695
3295	e2	5	LOADING	2346.695	2356.913
3296	e2	5	BUSY	2356.913	2414.289
3297	e2	5	UNLOADING	2414.289	2424.522
3298	e2	5	TRANSPORTING	2424.522	2435.412
3299	e2	5	SETUP	2435.412	2446.004
3300	e2	5	LOADING	2446.004	2456.659
3301	e2	5	BUSY	2456.659	2466.779
3302	e2	5	UNLOADING	2466.779	2477.432
3303	e2	5	TRANSPORTING	2477.432	2488.416
3304	e2	5	SETUP	2488.416	2499.008
3305	e2	5	LOADING	2499.008	2509.383
3306	e2	5	BUSY	2509.383	2519.846
3307	e2	5	UNLOADING	2519.846	2530.18
3308	e2	5	TRANSPORTING	2530.18	2540.623
3309	e2	5	SETUP	2540.623	2551.215
3310	e2	5	LOADING	2551.215	2562.214
3311	e2	5	BUSY	2562.214	2572.845
3312	e2	5	UNLOADING	2572.845	2583.754
3313	e2	5	TRANSPORTING	2583.754	2594.262
3314	e2	5	SETUP	2594.262	2604.691
3315	e2	5	LOADING	2604.691	2614.999
3316	e2	5	BUSY	2614.999	2673.944
3317	e2	5	UNLOADING	2673.944	2684.907
3318	e2	5	TRANSPORTING	2684.907	2695.116
3319	e2	5	SETUP	2695.116	2707.775
3320	e2	5	LOADING	2707.775	2718.33
3321	e2	5	BUSY	2718.33	2728.918
3322	e2	5	UNLOADING	2728.918	2739.707
3323	e2	5	TRANSPORTING	2739.707	2750.406
3324	e2	5	SETUP	2750.406	2763.065
3325	e2	5	LOADING	2763.065	2773.32
3326	e2	5	BUSY	2773.32	2784.098
3327	e2	5	UNLOADING	2784.098	2794.323
3328	e2	5	TRANSPORTING	2794.323	2805.306
3329	e2	5	SETUP	2805.306	2817.965
3330	e2	5	LOADING	2817.965	2828.801
3331	e2	5	BUSY	2828.801	2838.964
3332	e2	5	UNLOADING	2838.964	2849.602
3333	e2	5	TRANSPORTING	2849.602	2859.611
3334	e2	5	SETUP	2859.611	2869.818
3335	e2	5	LOADING	2869.818	2880.699
3336	e2	5	BUSY	2880.699	2939.588
3337	e2	5	UNLOADING	2939.588	2950.311
3338	e2	5	TRANSPORTING	2950.311	2960.82
3339	e2	5	SETUP	2960.82	2971.028
3340	e2	5	LOADING	2971.028	2981.182
3341	e2	5	BUSY	2981.182	3040.09
3342	e2	5	UNLOADING	3040.09	3050.914
3343	e2	5	TRANSPORTING	3050.914	3061.037
3344	e2	5	SETUP	3061.037	3071.245
3345	e2	5	LOADING	3071.245	3081.727
3346	e2	5	BUSY	3081.727	3137.276
3347	e2	5	UNLOADING	3137.276	3147.893
3348	e2	5	TRANSPORTING	3147.893	3157.921
3349	e2	5	SETUP	3157.921	3162.958
3350	e2	5	LOADING	3162.958	3173.032
3351	e2	5	BUSY	3173.032	3231.771
3352	e2	5	UNLOADING	3231.771	3242.051
3353	e2	5	TRANSPORTING	3242.051	3252.655
3354	e2	5	SETUP	3252.655	3263.009
3355	e2	5	LOADING	3263.009	3273.608
3356	e2	5	BUSY	3273.608	3283.9
3357	e2	5	UNLOADING	3283.9	3294.776
3358	e2	5	TRANSPORTING	3294.776	3305.521
3359	e2	5	SETUP	3305.521	3315.874
3360	e2	5	LOADING	3315.874	3326.25
3361	e2	5	BUSY	3326.25	3336.522
3362	e2	5	UNLOADING	3336.522	3347.251
3363	e2	5	TRANSPORTING	3347.251	3358.138
3364	e2	5	SETUP	3358.138	3368.492
3365	e2	5	LOADING	3368.492	3378.95
3366	e2	5	BUSY	3378.95	3389.812
3367	e2	5	UNLOADING	3389.812	3400.714
3368	e2	5	TRANSPORTING	3400.714	3410.777
3369	e2	5	SETUP	3410.777	3421.204
3370	e2	5	LOADING	3421.204	3432.203
3371	e2	5	BUSY	3432.203	3487.544
3372	e2	5	UNLOADING	3487.544	3498.13
3373	e2	5	TRANSPORTING	3498.13	3508.697
3374	e2	5	SETUP	3508.697	3519.125
3375	e2	5	LOADING	3519.125	3530.032
3376	e2	5	BUSY	3530.032	3586.388
3377	e2	5	UNLOADING	3586.388	3596.637
3378	e2	5	TRANSPORTING	3596.637	3607.343
3379	e2	5	SETUP	3607.343	3620.072
3380	e2	5	LOADING	3620.072	3630.388
3381	e2	5	BUSY	3630.388	3640.412
3382	e2	5	UNLOADING	3640.412	3650.863
3383	e2	5	TRANSPORTING	3650.863	3661.232
3384	e2	5	SETUP	3661.232	3673.961
3385	e2	5	LOADING	3673.961	3684.138
3386	e2	5	BUSY	3684.138	3694.814
3387	e2	5	UNLOADING	3694.814	3705.53
3388	e2	5	TRANSPORTING	3705.53	3716.273
3389	e2	5	SETUP	3716.273	3729.002
3390	e2	5	LOADING	3729.002	3739.592
3391	e2	5	BUSY	3739.592	3750.236
3392	e2	5	UNLOADING	3750.236	3760.347
3393	e2	5	TRANSPORTING	3760.347	3771.121
3394	e2	5	SETUP	3771.121	3784.178
3395	e2	5	LOADING	3784.178	3794.808
3396	e2	5	BUSY	3794.808	3854.917
3397	e2	5	UNLOADING	3854.917	3865.114
3398	e2	5	TRANSPORTING	3865.114	3875.869
3399	e2	5	SETUP	3875.869	3888.925
3400	e2	5	LOADING	3888.925	3898.968
3401	e2	5	BUSY	3898.968	3956.05
3402	e2	5	UNLOADING	3956.05	3966.837
3403	e2	5	TRANSPORTING	3966.837	3977.549
3404	e2	5	SETUP	3977.549	3990.606
3405	e2	5	LOADING	3990.606	4001.368
3406	e2	5	BUSY	4001.368	4056.534
3407	e2	5	UNLOADING	4056.534	4066.85
3408	e2	5	TRANSPORTING	4066.85	4077.517
3409	e2	5	SETUP	4077.517	4087.918
3410	e2	5	LOADING	4087.918	4098.662
3411	e2	5	BUSY	4098.662	4109.027
3412	e2	5	UNLOADING	4109.027	4119.791
3413	e2	5	TRANSPORTING	4119.791	4130.113
3414	e2	5	SETUP	4130.113	4140.514
3415	e2	5	LOADING	4140.514	4150.993
3416	e2	5	BUSY	4150.993	4161.124
3417	e2	5	UNLOADING	4161.124	4171.155
3418	e2	5	TRANSPORTING	4171.155	4181.6
3419	e2	5	SETUP	4181.6	4192
3420	e2	5	LOADING	4192	4202.72
3421	e2	5	BUSY	4202.72	4213.498
3422	e2	5	UNLOADING	4213.498	4223.786
3423	e2	5	TRANSPORTING	4223.786	4234.567
3424	e2	5	SETUP	4234.567	4247.763
3425	e2	5	LOADING	4247.763	4258.002
3426	e2	5	BUSY	4258.002	4315.45
3427	e2	5	UNLOADING	4315.45	4325.581
3428	e2	5	TRANSPORTING	4325.581	4335.815
3429	e2	5	SETUP	4335.815	4349.011
3430	e2	5	LOADING	4349.011	4359.583
3431	e2	5	BUSY	4359.583	4417.641
3432	e2	5	UNLOADING	4417.641	4427.891
3433	e2	5	TRANSPORTING	4427.891	4438.812
3434	e2	5	SETUP	4438.812	4452.007
3435	e2	5	LOADING	4452.007	4462.784
3436	e2	5	BUSY	4462.784	4519.117
3437	e2	5	UNLOADING	4519.117	4529.293
3438	e2	5	TRANSPORTING	4529.293	4539.737
3439	e2	5	SETUP	4539.737	4552.933
3440	e2	5	LOADING	4552.933	4563.535
3441	e2	5	BUSY	4563.535	4622.044
3442	e2	5	UNLOADING	4622.044	4632.347
3443	e2	5	TRANSPORTING	4632.347	4642.413
3444	e2	5	SETUP	4642.413	4655.608
3445	e2	5	LOADING	4655.608	4665.875
3446	e2	5	BUSY	4665.875	4722.135
3447	e2	5	UNLOADING	4722.135	4732.439
3448	e2	5	TRANSPORTING	4732.439	4742.811
3449	e2	5	SETUP	4742.811	4755.78
3450	e2	5	LOADING	4755.78	4766.168
3451	e2	5	BUSY	4766.168	4776.434
3452	e2	5	UNLOADING	4776.434	4786.466
3453	e2	5	TRANSPORTING	4786.466	4797.136
3454	e2	5	SETUP	4797.136	4810.104
3455	e2	5	LOADING	4810.104	4820.713
3456	e2	5	BUSY	4820.713	4830.892
3457	e2	5	UNLOADING	4830.892	4840.922
3458	e2	5	TRANSPORTING	4840.922	4851.63
3459	e2	5	SETUP	4851.63	4864.598
3460	e2	5	LOADING	4864.598	4874.714
3461	e2	5	BUSY	4874.714	4885.405
3462	e2	5	UNLOADING	4885.405	4895.754
3463	e2	5	TRANSPORTING	4895.754	4905.983
3464	e2	5	SETUP	4905.983	4918.696
3465	e2	5	LOADING	4918.696	4929.506
3466	e2	5	BUSY	4929.506	4987.338
3467	e2	5	UNLOADING	4987.338	4997.687
3468	e2	5	TRANSPORTING	4997.687	5007.74
3469	e2	5	SETUP	5007.74	5018.422
3470	e2	5	LOADING	5018.422	5029.005
3471	e2	5	BUSY	5029.005	5039.375
3472	e2	5	UNLOADING	5039.375	5050.321
3473	e2	5	TRANSPORTING	5050.321	5061.008
3474	e2	5	SETUP	5061.008	5071.689
3475	e2	5	LOADING	5071.689	5082.134
3476	e2	5	BUSY	5082.134	5092.841
3477	e2	5	UNLOADING	5092.841	5102.871
3478	e2	5	TRANSPORTING	5102.871	5113.53
3479	e2	5	SETUP	5113.53	5124.212
3480	e2	5	LOADING	5124.212	5135.027
3481	e2	5	BUSY	5135.027	5145.183
3482	e2	5	UNLOADING	5145.183	5155.636
3483	e2	5	TRANSPORTING	5155.636	5165.956
3484	e2	5	SETUP	5165.956	5176.478
3485	e2	5	LOADING	5176.478	5186.794
3486	e2	5	BUSY	5186.794	5245.622
3487	e2	5	UNLOADING	5245.622	5255.717
3488	e2	5	TRANSPORTING	5255.717	5266.676
3489	e2	5	SETUP	5266.676	5277.198
3490	e2	5	LOADING	5277.198	5287.222
3491	e2	5	BUSY	5287.222	5342.688
3492	e2	5	UNLOADING	5342.688	5352.74
3493	e2	5	TRANSPORTING	5352.74	5363.21
3494	e2	5	SETUP	5363.21	5373.732
3495	e2	5	LOADING	5373.732	5384.701
3496	e2	5	BUSY	5384.701	5441.626
3497	e2	5	UNLOADING	5441.626	5451.899
3498	e2	5	TRANSPORTING	5451.899	5461.91
3499	e2	5	SETUP	5461.91	5472.011
3500	e2	5	LOADING	5472.011	5482.83
3501	e2	5	BUSY	5482.83	5493.578
3502	e2	5	UNLOADING	5493.578	5503.957
3503	e2	5	TRANSPORTING	5503.957	5514.065
3504	e2	5	SETUP	5514.065	5524.166
3505	e2	5	LOADING	5524.166	5534.374
3506	e2	5	BUSY	5534.374	5545.319
3507	e2	5	UNLOADING	5545.319	5555.347
3508	e2	5	TRANSPORTING	5555.347	5566.094
3509	e2	5	SETUP	5566.094	5576.194
3510	e2	5	LOADING	5576.194	5587.133
3511	e2	5	BUSY	5587.133	5597.227
3512	e2	5	UNLOADING	5597.227	5608.186
3513	e2	5	TRANSPORTING	5608.186	5619.005
3514	e2	5	SETUP	5619.005	5629.839
3515	e2	5	LOADING	5629.839	5640.095
3516	e2	5	BUSY	5640.095	5698.618
3517	e2	5	UNLOADING	5698.618	5709.334
3518	e2	5	TRANSPORTING	5709.334	5720.136
3519	e2	5	SETUP	5720.136	5730.97
3520	e2	5	LOADING	5730.97	5741.089
3521	e2	5	BUSY	5741.089	5798.898
3522	e2	5	UNLOADING	5798.898	5809.641
3523	e2	5	TRANSPORTING	5809.641	5819.697
3524	e2	5	SETUP	5819.697	5830.531
3525	e2	5	LOADING	5830.531	5840.899
3526	e2	5	BUSY	5840.899	5900.752
3527	e2	5	UNLOADING	5900.752	5911.632
3528	e2	5	TRANSPORTING	5911.632	5921.692
3529	e2	5	SETUP	5921.692	5931.921
3530	e2	5	LOADING	5931.921	5942.144
3531	e2	5	BUSY	5942.144	5952.789
3532	e2	5	UNLOADING	5952.789	5963.082
3533	e2	5	TRANSPORTING	5963.082	5973.968
3534	e2	5	SETUP	5973.968	5984.197
3535	e2	5	LOADING	5984.197	5994.899
3536	e2	5	BUSY	5994.899	6005.082
3537	e2	5	UNLOADING	6005.082	6015.429
3538	e2	5	TRANSPORTING	6015.429	6025.469
3539	e2	5	SETUP	6025.469	6035.698
3540	e2	5	LOADING	6035.698	6046.495
3541	e2	5	BUSY	6046.495	6057.203
3542	e2	5	UNLOADING	6057.203	6067.669
3543	e2	5	TRANSPORTING	6067.669	6078.472
3544	e2	5	SETUP	6078.472	6088.952
3545	e2	5	LOADING	6088.952	6099.913
3546	e2	5	BUSY	6099.913	6156.223
3547	e2	5	UNLOADING	6156.223	6166.676
3548	e2	5	TRANSPORTING	6166.676	6177.157
3549	e2	5	SETUP	6177.157	6187.637
3550	e2	5	LOADING	6187.637	6197.745
3551	e2	5	BUSY	6197.745	6257.658
3552	e2	5	UNLOADING	6257.658	6268.523
3553	e2	5	TRANSPORTING	6268.523	6279.322
3554	e2	5	SETUP	6279.322	6289.801
3555	e2	5	LOADING	6289.801	6299.931
3556	e2	5	BUSY	6299.931	6359.837
3557	e2	5	UNLOADING	6359.837	6370.269
3558	e2	5	TRANSPORTING	6370.269	6380.399
3559	e2	5	SETUP	6380.399	6390.917
3560	e2	5	LOADING	6390.917	6401.471
3561	e2	5	BUSY	6401.471	6412.388
3562	e2	5	UNLOADING	6412.388	6422.768
3563	e2	5	TRANSPORTING	6422.768	6432.941
3564	e2	5	SETUP	6432.941	6443.458
3565	e2	5	LOADING	6443.458	6453.937
3566	e2	5	BUSY	6453.937	6464.812
3567	e2	5	UNLOADING	6464.812	6475.224
3568	e2	5	TRANSPORTING	6475.224	6485.754
3569	e2	5	SETUP	6485.754	6496.271
3570	e2	5	LOADING	6496.271	6506.432
3571	e2	5	BUSY	6506.432	6516.679
3572	e2	5	UNLOADING	6516.679	6527.531
3573	e2	5	TRANSPORTING	6527.531	6537.58
3574	e2	5	SETUP	6537.58	6547.607
3575	e2	5	LOADING	6547.607	6558.219
3576	e2	5	BUSY	6558.219	6614.815
3577	e2	5	UNLOADING	6614.815	6624.896
3578	e2	5	TRANSPORTING	6624.896	6635.668
3579	e2	5	SETUP	6635.668	6645.696
3580	e2	5	LOADING	6645.696	6656.299
3581	e2	5	BUSY	6656.299	6713.318
3582	e2	5	UNLOADING	6713.318	6723.95
3583	e2	5	TRANSPORTING	6723.95	6734.834
3584	e2	5	SETUP	6734.834	6744.862
3585	e2	5	LOADING	6744.862	6755.505
3586	e2	5	BUSY	6755.505	6810.878
3587	e2	5	UNLOADING	6810.878	6821.481
3588	e2	5	TRANSPORTING	6821.481	6832.033
3589	e2	5	SETUP	6832.033	6842.946
3590	e2	5	LOADING	6842.946	6853.89
3591	e2	5	BUSY	6853.89	6864.824
3592	e2	5	UNLOADING	6864.824	6874.997
3593	e2	5	TRANSPORTING	6874.997	6885.163
3594	e2	5	SETUP	6885.163	6896.076
3595	e2	5	LOADING	6896.076	6907.072
3596	e2	5	BUSY	6907.072	6917.809
3597	e2	5	UNLOADING	6917.809	6928.628
3598	e2	5	TRANSPORTING	6928.628	6939.21
3599	e2	5	SETUP	6939.21	6950.122
3600	e2	5	LOADING	6950.122	6960.536
3601	e2	5	BUSY	6960.536	6971.002
3602	e2	5	UNLOADING	6971.002	6981.67
3603	e2	5	TRANSPORTING	6981.67	6991.983
3604	e2	5	IDLE	6991.983	7231.366
3605	e2	5	SETUP	7231.366	7242.279
3606	e2	5	LOADING	7242.279	7253.001
3607	e2	5	BUSY	7253.001	7263.723
3608	e2	5	UNLOADING	7263.723	7274.244
3609	e2	5	TRANSPORTING	7274.244	7285.211
3610	e2	5	SETUP	7285.211	7296.124
3611	e2	5	LOADING	7296.124	7306.865
3612	e2	5	BUSY	7306.865	7317.715
3613	e2	5	UNLOADING	7317.715	7328.248
3614	e2	5	TRANSPORTING	7328.248	7338.516
3615	e2	5	SETUP	7338.516	7349.429
3616	e2	5	LOADING	7349.429	7360.123
3617	e2	5	BUSY	7360.123	7370.189
3618	e2	5	UNLOADING	7370.189	7380.708
3619	e2	5	TRANSPORTING	7380.708	7391.519
3620	a1	6	IDLE	0	8
3621	a1	6	LOADING	8	29.462
3622	a1	6	BUSY	29.462	263.689
3623	a1	6	UNLOADING	263.689	307.448
3624	a1	6	TRANSPORTING	307.448	309.507
3625	a1	6	LOADING	309.507	329.82
3626	a1	6	BUSY	329.82	563.33
3627	a1	6	UNLOADING	563.33	606.306
3628	a1	6	TRANSPORTING	606.306	608.347
3629	a1	6	LOADING	608.347	628.703
3630	a1	6	BUSY	628.703	865.862
3631	a1	6	UNLOADING	865.862	906.794
3632	a1	6	TRANSPORTING	906.794	908.818
3633	a1	6	LOADING	908.818	929.745
3634	a1	6	BUSY	929.745	1196.047
3635	a1	6	UNLOADING	1196.047	1238.078
3636	a1	6	TRANSPORTING	1238.078	1240.27
3637	a1	6	LOADING	1240.27	1261.446
3638	a1	6	BUSY	1261.446	1534.27
3639	a1	6	UNLOADING	1534.27	1578.203
3640	a1	6	TRANSPORTING	1578.203	1580.205
3641	a1	6	LOADING	1580.205	1601.651
3642	a1	6	BUSY	1601.651	1881.822
3643	a1	6	UNLOADING	1881.822	1924.29
3644	a1	6	TRANSPORTING	1924.29	1926.409
3645	a1	6	IDLE	1926.409	4579.03
3646	b1	6	IDLE	0	24
3647	b1	6	LOADING	24	45.462
3648	b1	6	BUSY	45.462	279.689
3649	b1	6	UNLOADING	279.689	323.448
3650	b1	6	TRANSPORTING	323.448	325.507
3651	b1	6	LOADING	325.507	345.82
3652	b1	6	BUSY	345.82	579.33
3653	b1	6	UNLOADING	579.33	622.306
3654	b1	6	TRANSPORTING	622.306	624.347
3655	b1	6	LOADING	624.347	644.703
3656	b1	6	BUSY	644.703	881.862
3657	b1	6	UNLOADING	881.862	922.794
3658	b1	6	TRANSPORTING	922.794	924.818
3659	b1	6	LOADING	924.818	945.745
3660	b1	6	BUSY	945.745	1212.047
3661	b1	6	UNLOADING	1212.047	1254.078
3662	b1	6	TRANSPORTING	1254.078	1256.27
3663	b1	6	LOADING	1256.27	1277.446
3664	b1	6	BUSY	1277.446	1550.27
3665	b1	6	UNLOADING	1550.27	1594.203
3666	b1	6	TRANSPORTING	1594.203	1596.205
3667	b1	6	LOADING	1596.205	1617.651
3668	b1	6	BUSY	1617.651	1897.822
3669	b1	6	UNLOADING	1897.822	1940.29
3670	b1	6	TRANSPORTING	1940.29	1942.409
3671	b1	6	IDLE	1942.409	4579.03
3672	c1	6	IDLE	0	309.507
3673	c1	6	LOADING	309.507	325.603
3674	c1	6	BUSY	325.603	356.833
3675	c1	6	UNLOADING	356.833	372.145
3676	c1	6	TRANSPORTING	372.145	374.212
3677	c1	6	IDLE	374.212	474.715
3678	c1	6	LOADING	474.715	491.167
3679	c1	6	BUSY	491.167	521.185
3680	c1	6	UNLOADING	521.185	537.631
3681	c1	6	TRANSPORTING	537.631	539.819
3682	c1	6	IDLE	539.819	572.031
3683	c1	6	LOADING	572.031	588.452
3684	c1	6	BUSY	588.452	621.263
3685	c1	6	UNLOADING	621.263	636.859
3686	c1	6	TRANSPORTING	636.859	638.928
3687	c1	6	LOADING	638.928	654.369
3688	c1	6	BUSY	654.369	685.889
3689	c1	6	UNLOADING	685.889	701.063
3690	c1	6	TRANSPORTING	701.063	703.217
3691	c1	6	IDLE	703.217	767.59
3692	c1	6	LOADING	767.59	783.58
3693	c1	6	BUSY	783.58	814.05
3694	c1	6	UNLOADING	814.05	829.618
3695	c1	6	TRANSPORTING	829.618	831.646
3696	c1	6	IDLE	831.646	855.142
3697	c1	6	LOADING	855.142	871.184
3698	c1	6	BUSY	871.184	903.6
3699	c1	6	UNLOADING	903.6	918.608
3700	c1	6	TRANSPORTING	918.608	920.712
3701	c1	6	IDLE	920.712	924.818
3702	c1	6	LOADING	924.818	940.934
3703	c1	6	BUSY	940.934	971.36
3704	c1	6	UNLOADING	971.36	987.083
3705	c1	6	TRANSPORTING	987.083	989.192
3706	c1	6	IDLE	989.192	1069.887
3707	c1	6	LOADING	1069.887	1085.752
3708	c1	6	BUSY	1085.752	1116.367
3709	c1	6	UNLOADING	1116.367	1132.302
3710	c1	6	TRANSPORTING	1132.302	1134.339
3711	c1	6	IDLE	1134.339	1162.671
3712	c1	6	LOADING	1162.671	1177.687
3713	c1	6	BUSY	1177.687	1208.17
3714	c1	6	UNLOADING	1208.17	1223.437
3715	c1	6	TRANSPORTING	1223.437	1225.545
3716	c1	6	IDLE	1225.545	4579.03
3717	d1	6	IDLE	0	325.507
3718	d1	6	LOADING	325.507	341.603
3719	d1	6	BUSY	341.603	372.833
3720	d1	6	UNLOADING	372.833	388.145
3721	d1	6	TRANSPORTING	388.145	390.212
3722	d1	6	IDLE	390.212	608.347
3723	d1	6	LOADING	608.347	624.798
3724	d1	6	BUSY	624.798	654.817
3725	d1	6	UNLOADING	654.817	671.262
3726	d1	6	TRANSPORTING	671.262	673.45
3727	d1	6	IDLE	673.45	908.818
3728	d1	6	LOADING	908.818	925.239
3729	d1	6	BUSY	925.239	958.05
3730	d1	6	UNLOADING	958.05	973.646
3731	d1	6	TRANSPORTING	973.646	975.716
3732	d1	6	IDLE	975.716	4579.03
3733	e1	6	IDLE	0	374.212
3734	e1	6	SETUP	374.212	386.704
3735	e1	6	LOADING	386.704	396.911
3736	e1	6	BUSY	396.911	453.741
3737	e1	6	UNLOADING	453.741	464.709
3738	e1	6	TRANSPORTING	464.709	474.715
3739	e1	6	SETUP	474.715	480.185
3740	e1	6	LOADING	480.185	491.132
3741	e1	6	BUSY	491.132	551.286
3742	e1	6	UNLOADING	551.286	561.683
3743	e1	6	TRANSPORTING	561.683	572.031
3744	e1	6	IDLE	572.031	673.45
3745	e1	6	LOADING	673.45	683.744
3746	e1	6	BUSY	683.744	741.53
3747	e1	6	UNLOADING	741.53	751.646
3748	e1	6	TRANSPORTING	751.646	762.417
3749	e1	6	SETUP	762.417	767.495
3750	e1	6	LOADING	767.495	777.873
3751	e1	6	BUSY	777.873	833.642
3752	e1	6	UNLOADING	833.642	844.337
3753	e1	6	TRANSPORTING	844.337	855.142
3754	e1	6	IDLE	855.142	975.716
3755	e1	6	LOADING	975.716	985.721
3756	e1	6	BUSY	985.721	1043.598
3757	e1	6	UNLOADING	1043.598	1054.342
3758	e1	6	TRANSPORTING	1054.342	1064.484
3759	e1	6	LOADING	1064.484	1074.966
3760	e1	6	BUSY	1074.966	1132.961
3761	e1	6	UNLOADING	1132.961	1143.538
3762	e1	6	TRANSPORTING	1143.538	1153.743
3763	e1	6	IDLE	1153.743	1240.27
3764	e1	6	SETUP	1240.27	1250.455
3765	e1	6	LOADING	1250.455	1260.466
3766	e1	6	BUSY	1260.466	1270.627
3767	e1	6	UNLOADING	1270.627	1280.805
3768	e1	6	TRANSPORTING	1280.805	1291.345
3769	e1	6	SETUP	1291.345	1296.468
3770	e1	6	LOADING	1296.468	1306.862
3771	e1	6	BUSY	1306.862	1317.08
3772	e1	6	UNLOADING	1317.08	1327.512
3773	e1	6	TRANSPORTING	1327.512	1337.745
3774	e1	6	IDLE	1337.745	1580.205
3775	e1	6	SETUP	1580.205	1585.224
3776	e1	6	LOADING	1585.224	1595.816
3777	e1	6	BUSY	1595.816	1606.471
3778	e1	6	UNLOADING	1606.471	1616.591
3779	e1	6	TRANSPORTING	1616.591	1627.244
3780	e1	6	SETUP	1627.244	1632.347
3781	e1	6	LOADING	1632.347	1642.722
3782	e1	6	BUSY	1642.722	1653.185
3783	e1	6	UNLOADING	1653.185	1663.519
3784	e1	6	TRANSPORTING	1663.519	1673.962
3785	e1	6	IDLE	1673.962	1926.409
3786	e1	6	SETUP	1926.409	1931.908
3787	e1	6	LOADING	1931.908	1942.538
3788	e1	6	BUSY	1942.538	1953.448
3789	e1	6	UNLOADING	1953.448	1963.956
3790	e1	6	TRANSPORTING	1963.956	1974.447
3791	e1	6	LOADING	1974.447	1984.876
3792	e1	6	BUSY	1984.876	1995.184
3793	e1	6	UNLOADING	1995.184	2005.901
3794	e1	6	TRANSPORTING	2005.901	2016.864
3795	e1	6	IDLE	2016.864	4579.03
3796	f1	6	IDLE	0	374.212
3797	f1	6	SETUP	374.212	386.704
3798	f1	6	LOADING	386.704	396.911
3799	f1	6	BUSY	396.911	453.741
3800	f1	6	UNLOADING	453.741	464.709
3801	f1	6	TRANSPORTING	464.709	474.715
3802	f1	6	SETUP	474.715	480.185
3803	f1	6	LOADING	480.185	491.132
3804	f1	6	BUSY	491.132	551.286
3805	f1	6	UNLOADING	551.286	561.683
3806	f1	6	TRANSPORTING	561.683	572.031
3807	f1	6	IDLE	572.031	673.45
3808	f1	6	LOADING	673.45	683.744
3809	f1	6	BUSY	683.744	741.53
3810	f1	6	UNLOADING	741.53	751.646
3811	f1	6	TRANSPORTING	751.646	762.417
3812	f1	6	LOADING	762.417	773.076
3813	f1	6	BUSY	773.076	828.939
3814	f1	6	UNLOADING	828.939	839.317
3815	f1	6	TRANSPORTING	839.317	849.457
3816	f1	6	IDLE	849.457	975.716
3817	f1	6	SETUP	975.716	981.118
3818	f1	6	LOADING	981.118	991.123
3819	f1	6	BUSY	991.123	1049.001
3820	f1	6	UNLOADING	1049.001	1059.745
3821	f1	6	TRANSPORTING	1059.745	1069.887
3822	f1	6	SETUP	1069.887	1075.159
3823	f1	6	LOADING	1075.159	1085.736
3824	f1	6	BUSY	1085.736	1141.863
3825	f1	6	UNLOADING	1141.863	1152.486
3826	f1	6	TRANSPORTING	1152.486	1162.671
3827	f1	6	IDLE	1162.671	1240.27
3828	f1	6	SETUP	1240.27	1250.431
3829	f1	6	LOADING	1250.431	1260.609
3830	f1	6	BUSY	1260.609	1271.15
3831	f1	6	UNLOADING	1271.15	1282.124
3832	f1	6	TRANSPORTING	1282.124	1292.369
3833	f1	6	SETUP	1292.369	1297.478
3834	f1	6	LOADING	1297.478	1307.91
3835	f1	6	BUSY	1307.91	1318.143
3836	f1	6	UNLOADING	1318.143	1329.033
3837	f1	6	TRANSPORTING	1329.033	1339.071
3838	f1	6	IDLE	1339.071	1580.205
3839	f1	6	SETUP	1580.205	1585.532
3840	f1	6	LOADING	1585.532	1595.652
3841	f1	6	BUSY	1595.652	1606.305
3842	f1	6	UNLOADING	1606.305	1617.289
3843	f1	6	TRANSPORTING	1617.289	1627.496
3844	f1	6	SETUP	1627.496	1632.727
3845	f1	6	LOADING	1632.727	1643.061
3846	f1	6	BUSY	1643.061	1653.504
3847	f1	6	UNLOADING	1653.504	1664.008
3848	f1	6	TRANSPORTING	1664.008	1675.007
3849	f1	6	IDLE	1675.007	1926.409
3850	f1	6	SETUP	1926.409	1931.863
3851	f1	6	LOADING	1931.863	1942.371
3852	f1	6	BUSY	1942.371	1952.862
3853	f1	6	UNLOADING	1952.862	1963.291
3854	f1	6	TRANSPORTING	1963.291	1973.599
3855	f1	6	LOADING	1973.599	1984.317
3856	f1	6	BUSY	1984.317	1995.279
3857	f1	6	UNLOADING	1995.279	2005.489
3858	f1	6	TRANSPORTING	2005.489	2015.661
3859	f1	6	IDLE	2015.661	4579.03
3860	g1	6	IDLE	0	374.212
3861	g1	6	SETUP	374.212	386.704
3862	g1	6	LOADING	386.704	396.911
3863	g1	6	BUSY	396.911	453.741
3864	g1	6	UNLOADING	453.741	464.709
3865	g1	6	TRANSPORTING	464.709	474.715
3866	g1	6	LOADING	474.715	485.679
3867	g1	6	BUSY	485.679	545.848
3868	g1	6	UNLOADING	545.848	556.795
3869	g1	6	TRANSPORTING	556.795	567.732
3870	g1	6	IDLE	567.732	673.45
3871	g1	6	SETUP	673.45	678.624
3872	g1	6	LOADING	678.624	688.918
3873	g1	6	BUSY	688.918	746.704
3874	g1	6	UNLOADING	746.704	756.82
3875	g1	6	TRANSPORTING	756.82	767.59
3876	g1	6	LOADING	767.59	778.25
3877	g1	6	BUSY	778.25	834.112
3878	g1	6	UNLOADING	834.112	844.491
3879	g1	6	TRANSPORTING	844.491	854.63
3880	g1	6	IDLE	854.63	975.716
3881	g1	6	SETUP	975.716	981.118
3882	g1	6	LOADING	981.118	991.123
3883	g1	6	BUSY	991.123	1049.001
3884	g1	6	UNLOADING	1049.001	1059.745
3885	g1	6	TRANSPORTING	1059.745	1069.887
3886	g1	6	LOADING	1069.887	1080.368
3887	g1	6	BUSY	1080.368	1138.363
3888	g1	6	UNLOADING	1138.363	1148.941
3889	g1	6	TRANSPORTING	1148.941	1159.145
3890	g1	6	IDLE	1159.145	1240.27
3891	g1	6	SETUP	1240.27	1250.455
3892	g1	6	LOADING	1250.455	1260.466
3893	g1	6	BUSY	1260.466	1270.627
3894	g1	6	UNLOADING	1270.627	1280.805
3895	g1	6	TRANSPORTING	1280.805	1291.345
3896	g1	6	SETUP	1291.345	1296.468
3897	g1	6	LOADING	1296.468	1306.862
3898	g1	6	BUSY	1306.862	1317.08
3899	g1	6	UNLOADING	1317.08	1327.512
3900	g1	6	TRANSPORTING	1327.512	1337.745
3901	g1	6	IDLE	1337.745	1580.205
3902	g1	6	SETUP	1580.205	1585.224
3903	g1	6	LOADING	1585.224	1595.816
3904	g1	6	BUSY	1595.816	1606.471
3905	g1	6	UNLOADING	1606.471	1616.591
3906	g1	6	TRANSPORTING	1616.591	1627.244
3907	g1	6	SETUP	1627.244	1632.347
3908	g1	6	LOADING	1632.347	1642.722
3909	g1	6	BUSY	1642.722	1653.185
3910	g1	6	UNLOADING	1653.185	1663.519
3911	g1	6	TRANSPORTING	1663.519	1673.962
3912	g1	6	IDLE	1673.962	1926.409
3913	g1	6	SETUP	1926.409	1931.908
3914	g1	6	LOADING	1931.908	1942.538
3915	g1	6	BUSY	1942.538	1953.448
3916	g1	6	UNLOADING	1953.448	1963.956
3917	g1	6	TRANSPORTING	1963.956	1974.447
3918	g1	6	LOADING	1974.447	1984.876
3919	g1	6	BUSY	1984.876	1995.184
3920	g1	6	UNLOADING	1995.184	2005.901
3921	g1	6	TRANSPORTING	2005.901	2016.864
3922	g1	6	IDLE	2016.864	4579.03
3923	a2	6	IDLE	0	1292.369
3924	a2	6	LOADING	1292.369	1313.831
3925	a2	6	BUSY	1313.831	1548.058
3926	a2	6	UNLOADING	1548.058	1591.817
3927	a2	6	TRANSPORTING	1591.817	1593.876
3928	a2	6	IDLE	1593.876	1627.496
3929	a2	6	LOADING	1627.496	1647.809
3930	a2	6	BUSY	1647.809	1881.319
3931	a2	6	UNLOADING	1881.319	1924.295
3932	a2	6	TRANSPORTING	1924.295	1926.336
3933	a2	6	IDLE	1926.336	1974.447
3934	a2	6	LOADING	1974.447	1994.803
3935	a2	6	BUSY	1994.803	2231.962
3936	a2	6	UNLOADING	2231.962	2272.895
3937	a2	6	TRANSPORTING	2272.895	2274.919
3938	a2	6	LOADING	2274.919	2295.846
3939	a2	6	BUSY	2295.846	2562.147
3940	a2	6	UNLOADING	2562.147	2604.178
3941	a2	6	TRANSPORTING	2604.178	2606.371
3942	a2	6	LOADING	2606.371	2627.546
3943	a2	6	BUSY	2627.546	2900.371
3944	a2	6	UNLOADING	2900.371	2944.303
3945	a2	6	TRANSPORTING	2944.303	2946.305
3946	a2	6	IDLE	2946.305	3360.969
3947	a2	6	LOADING	3360.969	3382.416
3948	a2	6	BUSY	3382.416	3662.587
3949	a2	6	UNLOADING	3662.587	3705.055
3950	a2	6	TRANSPORTING	3705.055	3707.173
3951	a2	6	IDLE	3707.173	4093.132
3952	a2	6	LOADING	4093.132	4114.34
3953	a2	6	BUSY	4114.34	4378.363
3954	a2	6	UNLOADING	4378.363	4420.056
3955	a2	6	TRANSPORTING	4420.056	4422.064
3956	a2	6	IDLE	4422.064	4579.03
3957	b2	6	IDLE	0	1339.071
3958	b2	6	LOADING	1339.071	1360.533
3959	b2	6	BUSY	1360.533	1594.76
3960	b2	6	UNLOADING	1594.76	1638.519
3961	b2	6	TRANSPORTING	1638.519	1640.578
3962	b2	6	IDLE	1640.578	1675.007
3963	b2	6	LOADING	1675.007	1695.321
3964	b2	6	BUSY	1695.321	1928.83
3965	b2	6	UNLOADING	1928.83	1971.806
3966	b2	6	TRANSPORTING	1971.806	1973.847
3967	b2	6	IDLE	1973.847	2016.864
3968	b2	6	LOADING	2016.864	2037.22
3969	b2	6	BUSY	2037.22	2274.379
3970	b2	6	UNLOADING	2274.379	2315.311
3971	b2	6	TRANSPORTING	2315.311	2317.335
3972	b2	6	LOADING	2317.335	2338.262
3973	b2	6	BUSY	2338.262	2604.564
3974	b2	6	UNLOADING	2604.564	2646.595
3975	b2	6	TRANSPORTING	2646.595	2648.787
3976	b2	6	IDLE	2648.787	3644.096
3977	b2	6	LOADING	3644.096	3665.271
3978	b2	6	BUSY	3665.271	3938.096
3979	b2	6	UNLOADING	3938.096	3982.028
3980	b2	6	TRANSPORTING	3982.028	3984.03
3981	b2	6	IDLE	3984.03	4579.03
3982	c2	6	IDLE	0	1593.876
3983	c2	6	LOADING	1593.876	1609.972
3984	c2	6	BUSY	1609.972	1641.202
3985	c2	6	UNLOADING	1641.202	1656.514
3986	c2	6	TRANSPORTING	1656.514	1658.58
3987	c2	6	IDLE	1658.58	1926.336
3988	c2	6	LOADING	1926.336	1942.787
3989	c2	6	BUSY	1942.787	1972.806
3990	c2	6	UNLOADING	1972.806	1989.251
3991	c2	6	TRANSPORTING	1989.251	1991.439
3992	c2	6	LOADING	1991.439	2007.86
3993	c2	6	BUSY	2007.86	2040.671
3994	c2	6	UNLOADING	2040.671	2056.267
3995	c2	6	TRANSPORTING	2056.267	2058.336
3996	c2	6	IDLE	2058.336	2246.151
3997	c2	6	LOADING	2246.151	2261.592
3998	c2	6	BUSY	2261.592	2293.112
3999	c2	6	UNLOADING	2293.112	2308.286
4000	c2	6	TRANSPORTING	2308.286	2310.44
4001	c2	6	IDLE	2310.44	2317.335
4002	c2	6	LOADING	2317.335	2333.325
4003	c2	6	BUSY	2333.325	2363.796
4004	c2	6	UNLOADING	2363.796	2379.363
4005	c2	6	TRANSPORTING	2379.363	2381.391
4006	c2	6	IDLE	2381.391	2529.447
4007	c2	6	LOADING	2529.447	2545.49
4008	c2	6	BUSY	2545.49	2577.905
4009	c2	6	UNLOADING	2577.905	2592.913
4010	c2	6	TRANSPORTING	2592.913	2595.018
4011	c2	6	IDLE	2595.018	3296.596
4012	c2	6	LOADING	3296.596	3312.712
4013	c2	6	BUSY	3312.712	3343.138
4014	c2	6	UNLOADING	3343.138	3358.86
4015	c2	6	TRANSPORTING	3358.86	3360.969
4016	c2	6	IDLE	3360.969	3579.643
4017	c2	6	LOADING	3579.643	3595.509
4018	c2	6	BUSY	3595.509	3626.124
4019	c2	6	UNLOADING	3626.124	3642.059
4020	c2	6	TRANSPORTING	3642.059	3644.096
4021	c2	6	IDLE	3644.096	4030.258
4022	c2	6	LOADING	4030.258	4045.274
4023	c2	6	BUSY	4045.274	4075.757
4024	c2	6	UNLOADING	4075.757	4091.024
4025	c2	6	TRANSPORTING	4091.024	4093.132
4026	c2	6	IDLE	4093.132	4579.03
4027	d2	6	IDLE	0	1640.578
4028	d2	6	LOADING	1640.578	1656.674
4029	d2	6	BUSY	1656.674	1687.905
4030	d2	6	UNLOADING	1687.905	1703.216
4031	d2	6	TRANSPORTING	1703.216	1705.283
4032	d2	6	IDLE	1705.283	1965.518
4033	d2	6	LOADING	1965.518	1981.97
4034	d2	6	BUSY	1981.97	2011.988
4035	d2	6	UNLOADING	2011.988	2028.434
4036	d2	6	TRANSPORTING	2028.434	2030.622
4037	d2	6	IDLE	2030.622	2274.919
4038	d2	6	LOADING	2274.919	2291.34
4039	d2	6	BUSY	2291.34	2324.151
4040	d2	6	UNLOADING	2324.151	2339.747
4041	d2	6	TRANSPORTING	2339.747	2341.816
4042	d2	6	IDLE	2341.816	4579.03
4043	e2	6	IDLE	0	1658.58
4044	e2	6	SETUP	1658.58	1671.073
4045	e2	6	LOADING	1671.073	1681.28
4046	e2	6	BUSY	1681.28	1738.11
4047	e2	6	UNLOADING	1738.11	1749.078
4048	e2	6	TRANSPORTING	1749.078	1759.084
4049	e2	6	SETUP	1759.084	1771.576
4050	e2	6	LOADING	1771.576	1782.516
4051	e2	6	BUSY	1782.516	1842.726
4052	e2	6	UNLOADING	1842.726	1853.663
4053	e2	6	TRANSPORTING	1853.663	1864.06
4054	e2	6	SETUP	1864.06	1876.552
4055	e2	6	LOADING	1876.552	1886.846
4056	e2	6	BUSY	1886.846	1944.632
4057	e2	6	UNLOADING	1944.632	1954.748
4058	e2	6	TRANSPORTING	1954.748	1965.518
4059	e2	6	SETUP	1965.518	1970.597
4060	e2	6	LOADING	1970.597	1980.975
4061	e2	6	BUSY	1980.975	2036.743
4062	e2	6	UNLOADING	2036.743	2047.438
4063	e2	6	TRANSPORTING	2047.438	2058.244
4064	e2	6	SETUP	2058.244	2063.322
4065	e2	6	LOADING	2063.322	2073.845
4066	e2	6	BUSY	2073.845	2132.937
4067	e2	6	UNLOADING	2132.937	2143.079
4068	e2	6	TRANSPORTING	2143.079	2153.561
4069	e2	6	SETUP	2153.561	2158.639
4070	e2	6	LOADING	2158.639	2169.216
4071	e2	6	BUSY	2169.216	2225.343
4072	e2	6	UNLOADING	2225.343	2235.967
4073	e2	6	TRANSPORTING	2235.967	2246.151
4074	e2	6	SETUP	2246.151	2251.232
4075	e2	6	LOADING	2251.232	2261.41
4076	e2	6	BUSY	2261.41	2319.382
4077	e2	6	UNLOADING	2319.382	2330.356
4078	e2	6	TRANSPORTING	2330.356	2340.601
4079	e2	6	SETUP	2340.601	2345.682
4080	e2	6	LOADING	2345.682	2355.9
4081	e2	6	BUSY	2355.9	2413.276
4082	e2	6	UNLOADING	2413.276	2423.509
4083	e2	6	TRANSPORTING	2423.509	2434.399
4084	e2	6	SETUP	2434.399	2439.479
4085	e2	6	LOADING	2439.479	2450.072
4086	e2	6	BUSY	2450.072	2508.675
4087	e2	6	UNLOADING	2508.675	2518.795
4088	e2	6	TRANSPORTING	2518.795	2529.447
4089	e2	6	SETUP	2529.447	2534.551
4090	e2	6	LOADING	2534.551	2544.925
4091	e2	6	BUSY	2544.925	2602.474
4092	e2	6	UNLOADING	2602.474	2612.807
4093	e2	6	TRANSPORTING	2612.807	2623.251
4094	e2	6	SETUP	2623.251	2636.449
4095	e2	6	LOADING	2636.449	2647.08
4096	e2	6	BUSY	2647.08	2657.989
4097	e2	6	UNLOADING	2657.989	2668.497
4098	e2	6	TRANSPORTING	2668.497	2678.988
4099	e2	6	SETUP	2678.988	2692.187
4100	e2	6	LOADING	2692.187	2702.495
4101	e2	6	BUSY	2702.495	2713.213
4102	e2	6	UNLOADING	2713.213	2724.175
4103	e2	6	TRANSPORTING	2724.175	2734.385
4104	e2	6	SETUP	2734.385	2747.583
4105	e2	6	LOADING	2747.583	2758.132
4106	e2	6	BUSY	2758.132	2768.688
4107	e2	6	UNLOADING	2768.688	2779.276
4108	e2	6	TRANSPORTING	2779.276	2790.065
4109	e2	6	SETUP	2790.065	2795.167
4110	e2	6	LOADING	2795.167	2805.422
4111	e2	6	BUSY	2805.422	2816.2
4112	e2	6	UNLOADING	2816.2	2826.425
4113	e2	6	TRANSPORTING	2826.425	2837.408
4114	e2	6	SETUP	2837.408	2842.51
4115	e2	6	LOADING	2842.51	2853.347
4116	e2	6	BUSY	2853.347	2863.51
4117	e2	6	UNLOADING	2863.51	2874.147
4118	e2	6	TRANSPORTING	2874.147	2884.156
4119	e2	6	SETUP	2884.156	2889.258
4120	e2	6	LOADING	2889.258	2899.466
4121	e2	6	BUSY	2899.466	2910.347
4122	e2	6	UNLOADING	2910.347	2921.054
4123	e2	6	TRANSPORTING	2921.054	2931.777
4124	e2	6	SETUP	2931.777	2942.764
4125	e2	6	LOADING	2942.764	2952.917
4126	e2	6	BUSY	2952.917	3011.826
4127	e2	6	UNLOADING	3011.826	3022.65
4128	e2	6	TRANSPORTING	3022.65	3032.773
4129	e2	6	SETUP	3032.773	3045.351
4130	e2	6	LOADING	3045.351	3055.451
4131	e2	6	BUSY	3055.451	3066.068
4132	e2	6	UNLOADING	3066.068	3076.096
4133	e2	6	TRANSPORTING	3076.096	3086.688
4134	e2	6	SETUP	3086.688	3099.266
4135	e2	6	LOADING	3099.266	3109.34
4136	e2	6	BUSY	3109.34	3120.02
4137	e2	6	UNLOADING	3120.02	3130.3
4138	e2	6	TRANSPORTING	3130.3	3140.904
4139	e2	6	SETUP	3140.904	3153.482
4140	e2	6	LOADING	3153.482	3163.836
4141	e2	6	BUSY	3163.836	3174.435
4142	e2	6	UNLOADING	3174.435	3184.727
4143	e2	6	TRANSPORTING	3184.727	3195.603
4144	e2	6	SETUP	3195.603	3208.111
4145	e2	6	LOADING	3208.111	3218.487
4146	e2	6	BUSY	3218.487	3274.979
4147	e2	6	UNLOADING	3274.979	3285.709
4148	e2	6	TRANSPORTING	3285.709	3296.596
4149	e2	6	SETUP	3296.596	3301.825
4150	e2	6	LOADING	3301.825	3312.687
4151	e2	6	BUSY	3312.687	3372.648
4152	e2	6	UNLOADING	3372.648	3382.71
4153	e2	6	TRANSPORTING	3382.71	3393.474
4154	e2	6	SETUP	3393.474	3398.703
4155	e2	6	LOADING	3398.703	3409.702
4156	e2	6	BUSY	3409.702	3465.042
4157	e2	6	UNLOADING	3465.042	3475.629
4158	e2	6	TRANSPORTING	3475.629	3486.196
4159	e2	6	SETUP	3486.196	3491.425
4160	e2	6	LOADING	3491.425	3502.332
4161	e2	6	BUSY	3502.332	3558.688
4162	e2	6	UNLOADING	3558.688	3568.936
4163	e2	6	TRANSPORTING	3568.936	3579.643
4164	e2	6	SETUP	3579.643	3584.872
4165	e2	6	LOADING	3584.872	3595.479
4166	e2	6	BUSY	3595.479	3652.214
4167	e2	6	UNLOADING	3652.214	3662.239
4168	e2	6	TRANSPORTING	3662.239	3672.69
4169	e2	6	SETUP	3672.69	3677.919
4170	e2	6	LOADING	3677.919	3688.382
4171	e2	6	BUSY	3688.382	3744.357
4172	e2	6	UNLOADING	3744.357	3755.033
4173	e2	6	TRANSPORTING	3755.033	3765.749
4174	e2	6	SETUP	3765.749	3778.864
4175	e2	6	LOADING	3778.864	3789.454
4176	e2	6	BUSY	3789.454	3800.098
4177	e2	6	UNLOADING	3800.098	3810.208
4178	e2	6	TRANSPORTING	3810.208	3820.983
4179	e2	6	SETUP	3820.983	3834.098
4180	e2	6	LOADING	3834.098	3844.978
4181	e2	6	BUSY	3844.978	3855.609
4182	e2	6	UNLOADING	3855.609	3866.538
4183	e2	6	TRANSPORTING	3866.538	3876.734
4184	e2	6	SETUP	3876.734	3889.849
4185	e2	6	LOADING	3889.849	3900.007
4186	e2	6	BUSY	3900.007	3910.049
4187	e2	6	UNLOADING	3910.049	3920.428
4188	e2	6	TRANSPORTING	3920.428	3931.214
4189	e2	6	SETUP	3931.214	3943.347
4190	e2	6	LOADING	3943.347	3954.109
4191	e2	6	BUSY	3954.109	4009.274
4192	e2	6	UNLOADING	4009.274	4019.591
4193	e2	6	TRANSPORTING	4019.591	4030.258
4194	e2	6	SETUP	4030.258	4040.658
4195	e2	6	LOADING	4040.658	4051.402
4196	e2	6	BUSY	4051.402	4061.767
4197	e2	6	UNLOADING	4061.767	4072.531
4198	e2	6	TRANSPORTING	4072.531	4082.854
4199	e2	6	SETUP	4082.854	4093.254
4200	e2	6	LOADING	4093.254	4103.733
4201	e2	6	BUSY	4103.733	4113.864
4202	e2	6	UNLOADING	4113.864	4123.896
4203	e2	6	TRANSPORTING	4123.896	4134.341
4204	e2	6	SETUP	4134.341	4144.741
4205	e2	6	LOADING	4144.741	4155.46
4206	e2	6	BUSY	4155.46	4166.238
4207	e2	6	UNLOADING	4166.238	4176.526
4208	e2	6	TRANSPORTING	4176.526	4187.308
4209	e2	6	IDLE	4187.308	4422.064
4210	e2	6	SETUP	4422.064	4432.465
4211	e2	6	LOADING	4432.465	4443.461
4212	e2	6	BUSY	4443.461	4453.7
4213	e2	6	UNLOADING	4453.7	4464.146
4214	e2	6	TRANSPORTING	4464.146	4474.276
4215	e2	6	SETUP	4474.276	4484.676
4216	e2	6	LOADING	4484.676	4495.333
4217	e2	6	BUSY	4495.333	4505.905
4218	e2	6	UNLOADING	4505.905	4516.461
4219	e2	6	TRANSPORTING	4516.461	4526.711
4220	e2	6	SETUP	4526.711	4537.112
4221	e2	6	LOADING	4537.112	4547.835
4222	e2	6	BUSY	4547.835	4558.612
4223	e2	6	UNLOADING	4558.612	4568.855
4224	e2	6	TRANSPORTING	4568.855	4579.03
4225	a1	7	IDLE	0	16
4226	a1	7	LOADING	16	37.462
4227	a1	7	BUSY	37.462	271.689
4228	a1	7	UNLOADING	271.689	315.448
4229	a1	7	TRANSPORTING	315.448	317.507
4230	a1	7	LOADING	317.507	337.82
4231	a1	7	BUSY	337.82	571.33
4232	a1	7	UNLOADING	571.33	614.306
4233	a1	7	TRANSPORTING	614.306	616.347
4234	a1	7	LOADING	616.347	636.703
4235	a1	7	BUSY	636.703	916.536
4236	a1	7	UNLOADING	916.536	957.468
4237	a1	7	TRANSPORTING	957.468	959.492
4238	a1	7	LOADING	959.492	980.419
4239	a1	7	BUSY	980.419	1246.721
4240	a1	7	UNLOADING	1246.721	1288.752
4241	a1	7	TRANSPORTING	1288.752	1290.944
4242	a1	7	LOADING	1290.944	1312.12
4243	a1	7	BUSY	1312.12	1584.944
4244	a1	7	UNLOADING	1584.944	1628.877
4245	a1	7	TRANSPORTING	1628.877	1630.878
4246	a1	7	IDLE	1630.878	2141.314
4247	a1	7	LOADING	2141.314	2162.761
4248	a1	7	BUSY	2162.761	2442.932
4249	a1	7	UNLOADING	2442.932	2485.4
4250	a1	7	TRANSPORTING	2485.4	2487.518
4251	a1	7	IDLE	2487.518	4373.358
4252	b1	7	IDLE	0	40
4253	b1	7	LOADING	40	61.462
4254	b1	7	BUSY	61.462	295.689
4255	b1	7	UNLOADING	295.689	339.448
4256	b1	7	TRANSPORTING	339.448	341.507
4257	b1	7	LOADING	341.507	361.82
4258	b1	7	BUSY	361.82	595.33
4259	b1	7	UNLOADING	595.33	638.306
4260	b1	7	TRANSPORTING	638.306	640.347
4261	b1	7	LOADING	640.347	660.703
4262	b1	7	BUSY	660.703	897.862
4263	b1	7	UNLOADING	897.862	938.794
4264	b1	7	TRANSPORTING	938.794	940.818
4265	b1	7	LOADING	940.818	961.745
4266	b1	7	BUSY	961.745	1228.047
4267	b1	7	UNLOADING	1228.047	1270.078
4268	b1	7	TRANSPORTING	1270.078	1272.27
4269	b1	7	LOADING	1272.27	1293.446
4270	b1	7	BUSY	1293.446	1566.27
4271	b1	7	UNLOADING	1566.27	1610.203
4272	b1	7	TRANSPORTING	1610.203	1612.205
4273	b1	7	LOADING	1612.205	1633.651
4274	b1	7	BUSY	1633.651	1870.115
4275	b1	7	UNLOADING	1870.115	1912.583
4276	b1	7	TRANSPORTING	1912.583	1914.701
4277	b1	7	IDLE	1914.701	4373.358
4278	c1	7	IDLE	0	317.507
4279	c1	7	LOADING	317.507	333.603
4280	c1	7	BUSY	333.603	364.833
4281	c1	7	UNLOADING	364.833	380.145
4282	c1	7	TRANSPORTING	380.145	382.212
4283	c1	7	IDLE	382.212	482.715
4284	c1	7	LOADING	482.715	499.167
4285	c1	7	BUSY	499.167	529.185
4286	c1	7	UNLOADING	529.185	545.631
4287	c1	7	TRANSPORTING	545.631	547.819
4288	c1	7	IDLE	547.819	575.732
4289	c1	7	LOADING	575.732	592.153
4290	c1	7	BUSY	592.153	624.964
4291	c1	7	UNLOADING	624.964	640.56
4292	c1	7	TRANSPORTING	640.56	642.63
4293	c1	7	LOADING	642.63	658.071
4294	c1	7	BUSY	658.071	689.59
4295	c1	7	UNLOADING	689.59	704.764
4296	c1	7	TRANSPORTING	704.764	706.918
4297	c1	7	IDLE	706.918	769.559
4298	c1	7	LOADING	769.559	785.549
4299	c1	7	BUSY	785.549	816.019
4300	c1	7	UNLOADING	816.019	831.587
4301	c1	7	TRANSPORTING	831.587	833.615
4302	c1	7	IDLE	833.615	859.73
4303	c1	7	LOADING	859.73	875.772
4304	c1	7	BUSY	875.772	908.188
4305	c1	7	UNLOADING	908.188	923.196
4306	c1	7	TRANSPORTING	923.196	925.3
4307	c1	7	IDLE	925.3	940.818
4308	c1	7	LOADING	940.818	956.934
4309	c1	7	BUSY	956.934	987.36
4310	c1	7	UNLOADING	987.36	1003.083
4311	c1	7	TRANSPORTING	1003.083	1005.192
4312	c1	7	IDLE	1005.192	1111.061
4313	c1	7	LOADING	1111.061	1126.927
4314	c1	7	BUSY	1126.927	1157.542
4315	c1	7	UNLOADING	1157.542	1173.477
4316	c1	7	TRANSPORTING	1173.477	1175.514
4317	c1	7	IDLE	1175.514	1914.701
4318	c1	7	LOADING	1914.701	1929.717
4319	c1	7	BUSY	1929.717	1960.2
4320	c1	7	UNLOADING	1960.2	1975.467
4321	c1	7	TRANSPORTING	1975.467	1977.575
4322	c1	7	IDLE	1977.575	2076.482
4323	c1	7	LOADING	2076.482	2092.943
4324	c1	7	BUSY	2092.943	2123.679
4325	c1	7	UNLOADING	2123.679	2139.271
4326	c1	7	TRANSPORTING	2139.271	2141.314
4327	c1	7	IDLE	2141.314	4373.358
4328	d1	7	IDLE	0	341.507
4329	d1	7	LOADING	341.507	357.603
4330	d1	7	BUSY	357.603	388.833
4331	d1	7	UNLOADING	388.833	404.145
4332	d1	7	TRANSPORTING	404.145	406.212
4333	d1	7	IDLE	406.212	616.347
4334	d1	7	LOADING	616.347	632.798
4335	d1	7	BUSY	632.798	662.817
4336	d1	7	UNLOADING	662.817	679.262
4337	d1	7	TRANSPORTING	679.262	681.45
4338	d1	7	IDLE	681.45	4373.358
4339	e1	7	IDLE	0	382.212
4340	e1	7	SETUP	382.212	394.704
4341	e1	7	LOADING	394.704	404.911
4342	e1	7	BUSY	404.911	461.741
4343	e1	7	UNLOADING	461.741	472.709
4344	e1	7	TRANSPORTING	472.709	482.715
4345	e1	7	LOADING	482.715	493.679
4346	e1	7	BUSY	493.679	553.848
4347	e1	7	UNLOADING	553.848	564.795
4348	e1	7	TRANSPORTING	564.795	575.732
4349	e1	7	IDLE	575.732	681.45
4350	e1	7	LOADING	681.45	691.847
4351	e1	7	BUSY	691.847	748.759
4352	e1	7	UNLOADING	748.759	759.053
4353	e1	7	TRANSPORTING	759.053	769.559
4354	e1	7	LOADING	769.559	779.675
4355	e1	7	BUSY	779.675	838.913
4356	e1	7	UNLOADING	838.913	849.573
4357	e1	7	TRANSPORTING	849.573	859.73
4358	e1	7	IDLE	859.73	959.492
4359	e1	7	SETUP	959.492	969.632
4360	e1	7	LOADING	969.632	980.327
4361	e1	7	BUSY	980.327	991.132
4362	e1	7	UNLOADING	991.132	1001.137
4363	e1	7	TRANSPORTING	1001.137	1011.66
4364	e1	7	SETUP	1011.66	1021.802
4365	e1	7	LOADING	1021.802	1032.284
4366	e1	7	BUSY	1032.284	1090.279
4367	e1	7	UNLOADING	1090.279	1100.856
4368	e1	7	TRANSPORTING	1100.856	1111.061
4369	e1	7	IDLE	1111.061	1272.27
4370	e1	7	SETUP	1272.27	1282.455
4371	e1	7	LOADING	1282.455	1292.466
4372	e1	7	BUSY	1292.466	1302.627
4373	e1	7	UNLOADING	1302.627	1312.805
4374	e1	7	TRANSPORTING	1312.805	1323.345
4375	e1	7	LOADING	1323.345	1334.319
4376	e1	7	BUSY	1334.319	1344.564
4377	e1	7	UNLOADING	1344.564	1354.959
4378	e1	7	TRANSPORTING	1354.959	1365.176
4379	e1	7	IDLE	1365.176	1612.205
4380	e1	7	LOADING	1612.205	1622.637
4381	e1	7	BUSY	1622.637	1632.87
4382	e1	7	UNLOADING	1632.87	1643.76
4383	e1	7	TRANSPORTING	1643.76	1653.798
4384	e1	7	LOADING	1653.798	1664.39
4385	e1	7	BUSY	1664.39	1675.046
4386	e1	7	UNLOADING	1675.046	1685.165
4387	e1	7	TRANSPORTING	1685.165	1695.818
4388	e1	7	IDLE	1695.818	1977.575
4389	e1	7	SETUP	1977.575	1987.782
4390	e1	7	LOADING	1987.782	1998.157
4391	e1	7	BUSY	1998.157	2055.705
4392	e1	7	UNLOADING	2055.705	2066.039
4393	e1	7	TRANSPORTING	2066.039	2076.482
4394	e1	7	IDLE	2076.482	2487.518
4395	e1	7	SETUP	2487.518	2498.517
4396	e1	7	LOADING	2498.517	2509.148
4397	e1	7	BUSY	2509.148	2520.057
4398	e1	7	UNLOADING	2520.057	2530.565
4399	e1	7	TRANSPORTING	2530.565	2541.056
4400	e1	7	IDLE	2541.056	4373.358
4401	f1	7	IDLE	0	382.212
4402	f1	7	SETUP	382.212	394.704
4403	f1	7	LOADING	394.704	404.911
4404	f1	7	BUSY	404.911	461.741
4405	f1	7	UNLOADING	461.741	472.709
4406	f1	7	TRANSPORTING	472.709	482.715
4407	f1	7	LOADING	482.715	493.679
4408	f1	7	BUSY	493.679	553.848
4409	f1	7	UNLOADING	553.848	564.795
4410	f1	7	TRANSPORTING	564.795	575.732
4411	f1	7	IDLE	575.732	681.45
4412	f1	7	LOADING	681.45	691.847
4413	f1	7	BUSY	691.847	748.759
4414	f1	7	UNLOADING	748.759	759.053
4415	f1	7	TRANSPORTING	759.053	769.559
4416	f1	7	LOADING	769.559	779.675
4417	f1	7	BUSY	779.675	838.913
4418	f1	7	UNLOADING	838.913	849.573
4419	f1	7	TRANSPORTING	849.573	859.73
4420	f1	7	IDLE	859.73	959.492
4421	f1	7	SETUP	959.492	969.632
4422	f1	7	LOADING	969.632	980.327
4423	f1	7	BUSY	980.327	991.132
4424	f1	7	UNLOADING	991.132	1001.137
4425	f1	7	TRANSPORTING	1001.137	1011.66
4426	f1	7	SETUP	1011.66	1021.802
4427	f1	7	LOADING	1021.802	1032.284
4428	f1	7	BUSY	1032.284	1090.279
4429	f1	7	UNLOADING	1090.279	1100.856
4430	f1	7	TRANSPORTING	1100.856	1111.061
4431	f1	7	IDLE	1111.061	1272.27
4432	f1	7	SETUP	1272.27	1282.455
4433	f1	7	LOADING	1282.455	1292.466
4434	f1	7	BUSY	1292.466	1302.627
4435	f1	7	UNLOADING	1302.627	1312.805
4436	f1	7	TRANSPORTING	1312.805	1323.345
4437	f1	7	LOADING	1323.345	1334.319
4438	f1	7	BUSY	1334.319	1344.564
4439	f1	7	UNLOADING	1344.564	1354.959
4440	f1	7	TRANSPORTING	1354.959	1365.176
4441	f1	7	IDLE	1365.176	1612.205
4442	f1	7	LOADING	1612.205	1622.637
4443	f1	7	BUSY	1622.637	1632.87
4444	f1	7	UNLOADING	1632.87	1643.76
4445	f1	7	TRANSPORTING	1643.76	1653.798
4446	f1	7	LOADING	1653.798	1664.39
4447	f1	7	BUSY	1664.39	1675.046
4448	f1	7	UNLOADING	1675.046	1685.165
4449	f1	7	TRANSPORTING	1685.165	1695.818
4450	f1	7	IDLE	1695.818	1977.575
4451	f1	7	SETUP	1977.575	1987.782
4452	f1	7	LOADING	1987.782	1998.157
4453	f1	7	BUSY	1998.157	2055.705
4454	f1	7	UNLOADING	2055.705	2066.039
4455	f1	7	TRANSPORTING	2066.039	2076.482
4456	f1	7	IDLE	2076.482	2487.518
4457	f1	7	SETUP	2487.518	2498.517
4458	f1	7	LOADING	2498.517	2509.148
4459	f1	7	BUSY	2509.148	2520.057
4460	f1	7	UNLOADING	2520.057	2530.565
4461	f1	7	TRANSPORTING	2530.565	2541.056
4462	f1	7	IDLE	2541.056	4373.358
4463	g1	7	IDLE	0	382.212
4464	g1	7	SETUP	382.212	394.704
4465	g1	7	LOADING	394.704	404.911
4466	g1	7	BUSY	404.911	461.741
4467	g1	7	UNLOADING	461.741	472.709
4468	g1	7	TRANSPORTING	472.709	482.715
4469	g1	7	LOADING	482.715	493.679
4470	g1	7	BUSY	493.679	553.848
4471	g1	7	UNLOADING	553.848	564.795
4472	g1	7	TRANSPORTING	564.795	575.732
4473	g1	7	IDLE	575.732	681.45
4474	g1	7	LOADING	681.45	691.847
4475	g1	7	BUSY	691.847	748.759
4476	g1	7	UNLOADING	748.759	759.053
4477	g1	7	TRANSPORTING	759.053	769.559
4478	g1	7	LOADING	769.559	779.675
4479	g1	7	BUSY	779.675	838.913
4480	g1	7	UNLOADING	838.913	849.573
4481	g1	7	TRANSPORTING	849.573	859.73
4482	g1	7	IDLE	859.73	959.492
4483	g1	7	SETUP	959.492	969.632
4484	g1	7	LOADING	969.632	980.327
4485	g1	7	BUSY	980.327	991.132
4486	g1	7	UNLOADING	991.132	1001.137
4487	g1	7	TRANSPORTING	1001.137	1011.66
4488	g1	7	SETUP	1011.66	1021.802
4489	g1	7	LOADING	1021.802	1032.284
4490	g1	7	BUSY	1032.284	1090.279
4491	g1	7	UNLOADING	1090.279	1100.856
4492	g1	7	TRANSPORTING	1100.856	1111.061
4493	g1	7	IDLE	1111.061	1272.27
4494	g1	7	SETUP	1272.27	1282.455
4495	g1	7	LOADING	1282.455	1292.466
4496	g1	7	BUSY	1292.466	1302.627
4497	g1	7	UNLOADING	1302.627	1312.805
4498	g1	7	TRANSPORTING	1312.805	1323.345
4499	g1	7	LOADING	1323.345	1334.319
4500	g1	7	BUSY	1334.319	1344.564
4501	g1	7	UNLOADING	1344.564	1354.959
4502	g1	7	TRANSPORTING	1354.959	1365.176
4503	g1	7	IDLE	1365.176	1612.205
4504	g1	7	LOADING	1612.205	1622.637
4505	g1	7	BUSY	1622.637	1632.87
4506	g1	7	UNLOADING	1632.87	1643.76
4507	g1	7	TRANSPORTING	1643.76	1653.798
4508	g1	7	LOADING	1653.798	1664.39
4509	g1	7	BUSY	1664.39	1675.046
4510	g1	7	UNLOADING	1675.046	1685.165
4511	g1	7	TRANSPORTING	1685.165	1695.818
4512	g1	7	IDLE	1695.818	1977.575
4513	g1	7	SETUP	1977.575	1987.782
4514	g1	7	LOADING	1987.782	1998.157
4515	g1	7	BUSY	1998.157	2055.705
4516	g1	7	UNLOADING	2055.705	2066.039
4517	g1	7	TRANSPORTING	2066.039	2076.482
4518	g1	7	IDLE	2076.482	2487.518
4519	g1	7	SETUP	2487.518	2498.517
4520	g1	7	LOADING	2498.517	2509.148
4521	g1	7	BUSY	2509.148	2520.057
4522	g1	7	UNLOADING	2520.057	2530.565
4523	g1	7	TRANSPORTING	2530.565	2541.056
4524	g1	7	IDLE	2541.056	4373.358
4525	a2	7	IDLE	0	1011.66
4526	a2	7	LOADING	1011.66	1033.122
4527	a2	7	BUSY	1033.122	1267.349
4528	a2	7	UNLOADING	1267.349	1311.108
4529	a2	7	TRANSPORTING	1311.108	1313.167
4530	a2	7	IDLE	1313.167	1323.345
4531	a2	7	LOADING	1323.345	1343.659
4532	a2	7	BUSY	1343.659	1577.168
4533	a2	7	UNLOADING	1577.168	1620.144
4534	a2	7	TRANSPORTING	1620.144	1622.185
4535	a2	7	IDLE	1622.185	1653.798
4536	a2	7	LOADING	1653.798	1674.154
4537	a2	7	BUSY	1674.154	1911.313
4538	a2	7	UNLOADING	1911.313	1952.246
4539	a2	7	TRANSPORTING	1952.246	1954.27
4540	a2	7	LOADING	1954.27	1975.196
4541	a2	7	BUSY	1975.196	2241.498
4542	a2	7	UNLOADING	2241.498	2283.529
4543	a2	7	TRANSPORTING	2283.529	2285.721
4544	a2	7	IDLE	2285.721	2356.226
4545	a2	7	LOADING	2356.226	2377.402
4546	a2	7	BUSY	2377.402	2650.226
4547	a2	7	UNLOADING	2650.226	2694.159
4548	a2	7	TRANSPORTING	2694.159	2696.161
4549	a2	7	IDLE	2696.161	3129.312
4550	a2	7	LOADING	3129.312	3150.759
4551	a2	7	BUSY	3150.759	3430.93
4552	a2	7	UNLOADING	3430.93	3473.398
4553	a2	7	TRANSPORTING	3473.398	3475.516
4554	a2	7	IDLE	3475.516	3885.727
4555	a2	7	LOADING	3885.727	3906.935
4556	a2	7	BUSY	3906.935	4170.958
4557	a2	7	UNLOADING	4170.958	4212.651
4558	a2	7	TRANSPORTING	4212.651	4214.66
4559	a2	7	IDLE	4214.66	4373.358
4560	b2	7	IDLE	0	1365.176
4561	b2	7	LOADING	1365.176	1386.638
4562	b2	7	BUSY	1386.638	1620.865
4563	b2	7	UNLOADING	1620.865	1664.624
4564	b2	7	TRANSPORTING	1664.624	1666.683
4565	b2	7	IDLE	1666.683	1695.818
4566	b2	7	LOADING	1695.818	1716.131
4567	b2	7	BUSY	1716.131	1949.641
4568	b2	7	UNLOADING	1949.641	1992.617
4569	b2	7	TRANSPORTING	1992.617	1994.658
4570	b2	7	IDLE	1994.658	2056.255
4571	b2	7	LOADING	2056.255	2076.611
4572	b2	7	BUSY	2076.611	2356.444
4573	b2	7	UNLOADING	2356.444	2397.377
4574	b2	7	TRANSPORTING	2397.377	2399.401
4575	b2	7	IDLE	2399.401	2541.056
4576	b2	7	LOADING	2541.056	2561.983
4577	b2	7	BUSY	2561.983	2794.489
4578	b2	7	UNLOADING	2794.489	2836.52
4579	b2	7	TRANSPORTING	2836.52	2838.712
4580	b2	7	IDLE	2838.712	3429.133
4581	b2	7	LOADING	3429.133	3450.308
4582	b2	7	BUSY	3450.308	3723.133
4583	b2	7	UNLOADING	3723.133	3767.065
4584	b2	7	TRANSPORTING	3767.065	3769.067
4585	b2	7	IDLE	3769.067	4373.358
4586	c2	7	IDLE	0	1313.167
4587	c2	7	LOADING	1313.167	1329.264
4588	c2	7	BUSY	1329.264	1360.494
4589	c2	7	UNLOADING	1360.494	1375.805
4590	c2	7	TRANSPORTING	1375.805	1377.872
4591	c2	7	IDLE	1377.872	1622.185
4592	c2	7	LOADING	1622.185	1638.637
4593	c2	7	BUSY	1638.637	1668.655
4594	c2	7	UNLOADING	1668.655	1685.101
4595	c2	7	TRANSPORTING	1685.101	1687.289
4596	c2	7	LOADING	1687.289	1703.709
4597	c2	7	BUSY	1703.709	1736.521
4598	c2	7	UNLOADING	1736.521	1752.116
4599	c2	7	TRANSPORTING	1752.116	1754.186
4600	c2	7	IDLE	1754.186	1954.27
4601	c2	7	LOADING	1954.27	1969.711
4602	c2	7	BUSY	1969.711	2001.23
4603	c2	7	UNLOADING	2001.23	2016.404
4604	c2	7	TRANSPORTING	2016.404	2018.558
4605	c2	7	LOADING	2018.558	2034.548
4606	c2	7	BUSY	2034.548	2065.018
4607	c2	7	UNLOADING	2065.018	2080.586
4608	c2	7	TRANSPORTING	2080.586	2082.614
4609	c2	7	IDLE	2082.614	2290.656
4610	c2	7	LOADING	2290.656	2306.698
4611	c2	7	BUSY	2306.698	2339.114
4612	c2	7	UNLOADING	2339.114	2354.122
4613	c2	7	TRANSPORTING	2354.122	2356.226
4614	c2	7	IDLE	2356.226	2838.712
4615	c2	7	LOADING	2838.712	2854.828
4616	c2	7	BUSY	2854.828	2885.254
4617	c2	7	UNLOADING	2885.254	2900.977
4618	c2	7	TRANSPORTING	2900.977	2903.086
4619	c2	7	IDLE	2903.086	3064.86
4620	c2	7	LOADING	3064.86	3080.726
4621	c2	7	BUSY	3080.726	3111.34
4622	c2	7	UNLOADING	3111.34	3127.276
4623	c2	7	TRANSPORTING	3127.276	3129.312
4624	c2	7	IDLE	3129.312	3366.258
4625	c2	7	LOADING	3366.258	3381.274
4626	c2	7	BUSY	3381.274	3411.757
4627	c2	7	UNLOADING	3411.757	3427.025
4628	c2	7	TRANSPORTING	3427.025	3429.133
4629	c2	7	IDLE	3429.133	3820.895
4630	c2	7	LOADING	3820.895	3837.356
4631	c2	7	BUSY	3837.356	3868.092
4632	c2	7	UNLOADING	3868.092	3883.684
4633	c2	7	TRANSPORTING	3883.684	3885.727
4634	c2	7	IDLE	3885.727	4373.358
4635	d2	7	IDLE	0	1666.683
4636	d2	7	LOADING	1666.683	1682.78
4637	d2	7	BUSY	1682.78	1714.01
4638	d2	7	UNLOADING	1714.01	1729.321
4639	d2	7	TRANSPORTING	1729.321	1731.388
4640	d2	7	IDLE	1731.388	1991.152
4641	d2	7	LOADING	1991.152	2007.603
4642	d2	7	BUSY	2007.603	2037.622
4643	d2	7	UNLOADING	2037.622	2054.067
4644	d2	7	TRANSPORTING	2054.067	2056.255
4645	d2	7	IDLE	2056.255	4373.358
4646	e2	7	IDLE	0	1377.872
4647	e2	7	SETUP	1377.872	1390.364
4648	e2	7	LOADING	1390.364	1400.572
4649	e2	7	BUSY	1400.572	1457.402
4650	e2	7	UNLOADING	1457.402	1468.369
4651	e2	7	TRANSPORTING	1468.369	1478.376
4652	e2	7	SETUP	1478.376	1490.868
4653	e2	7	LOADING	1490.868	1501.807
4654	e2	7	BUSY	1501.807	1562.017
4655	e2	7	UNLOADING	1562.017	1572.954
4656	e2	7	TRANSPORTING	1572.954	1583.351
4657	e2	7	SETUP	1583.351	1595.843
4658	e2	7	LOADING	1595.843	1606.137
4659	e2	7	BUSY	1606.137	1663.923
4660	e2	7	UNLOADING	1663.923	1674.039
4661	e2	7	TRANSPORTING	1674.039	1684.81
4662	e2	7	IDLE	1684.81	1687.289
4663	e2	7	SETUP	1687.289	1699.781
4664	e2	7	LOADING	1699.781	1709.937
4665	e2	7	BUSY	1709.937	1767.018
4666	e2	7	UNLOADING	1767.018	1777.157
4667	e2	7	TRANSPORTING	1777.157	1787.852
4668	e2	7	SETUP	1787.852	1800.344
4669	e2	7	LOADING	1800.344	1810.349
4670	e2	7	BUSY	1810.349	1868.227
4671	e2	7	UNLOADING	1868.227	1878.971
4672	e2	7	TRANSPORTING	1878.971	1889.113
4673	e2	7	SETUP	1889.113	1901.605
4674	e2	7	LOADING	1901.605	1912.149
4675	e2	7	BUSY	1912.149	1970.323
4676	e2	7	UNLOADING	1970.323	1980.528
4677	e2	7	TRANSPORTING	1980.528	1991.152
4678	e2	7	SETUP	1991.152	2003.644
4679	e2	7	LOADING	2003.644	2013.654
4680	e2	7	BUSY	2013.654	2069.54
4681	e2	7	UNLOADING	2069.54	2079.718
4682	e2	7	TRANSPORTING	2079.718	2090.259
4683	e2	7	SETUP	2090.259	2102.751
4684	e2	7	LOADING	2102.751	2112.996
4685	e2	7	BUSY	2112.996	2170.166
4686	e2	7	UNLOADING	2170.166	2180.384
4687	e2	7	TRANSPORTING	2180.384	2190.816
4688	e2	7	SETUP	2190.816	2203.308
4689	e2	7	LOADING	2203.308	2214.198
4690	e2	7	BUSY	2214.198	2269.408
4691	e2	7	UNLOADING	2269.408	2280.001
4692	e2	7	TRANSPORTING	2280.001	2290.656
4693	e2	7	SETUP	2290.656	2301.308
4694	e2	7	LOADING	2301.308	2312.293
4695	e2	7	BUSY	2312.293	2322.499
4696	e2	7	UNLOADING	2322.499	2332.874
4697	e2	7	TRANSPORTING	2332.874	2343.337
4698	e2	7	SETUP	2343.337	2353.99
4699	e2	7	LOADING	2353.99	2364.433
4700	e2	7	BUSY	2364.433	2374.937
4701	e2	7	UNLOADING	2374.937	2385.936
4702	e2	7	TRANSPORTING	2385.936	2396.567
4703	e2	7	SETUP	2396.567	2407.219
4704	e2	7	LOADING	2407.219	2417.727
4705	e2	7	BUSY	2417.727	2428.218
4706	e2	7	UNLOADING	2428.218	2438.647
4707	e2	7	TRANSPORTING	2438.647	2448.955
4708	e2	7	SETUP	2448.955	2459.608
4709	e2	7	LOADING	2459.608	2470.57
4710	e2	7	BUSY	2470.57	2480.779
4711	e2	7	UNLOADING	2480.779	2490.952
4712	e2	7	TRANSPORTING	2490.952	2501.501
4713	e2	7	SETUP	2501.501	2512.154
4714	e2	7	LOADING	2512.154	2522.741
4715	e2	7	BUSY	2522.741	2533.531
4716	e2	7	UNLOADING	2533.531	2544.23
4717	e2	7	TRANSPORTING	2544.23	2554.434
4718	e2	7	SETUP	2554.434	2565.087
4719	e2	7	LOADING	2565.087	2575.865
4720	e2	7	BUSY	2575.865	2586.09
4721	e2	7	UNLOADING	2586.09	2597.073
4722	e2	7	TRANSPORTING	2597.073	2607.876
4723	e2	7	SETUP	2607.876	2618.039
4724	e2	7	LOADING	2618.039	2628.677
4725	e2	7	BUSY	2628.677	2683.725
4726	e2	7	UNLOADING	2683.725	2694.356
4727	e2	7	TRANSPORTING	2694.356	2704.564
4728	e2	7	SETUP	2704.564	2715.271
4729	e2	7	LOADING	2715.271	2725.995
4730	e2	7	BUSY	2725.995	2736.504
4731	e2	7	UNLOADING	2736.504	2747.491
4732	e2	7	TRANSPORTING	2747.491	2757.645
4733	e2	7	SETUP	2757.645	2768.352
4734	e2	7	LOADING	2768.352	2779.176
4735	e2	7	BUSY	2779.176	2789.299
4736	e2	7	UNLOADING	2789.299	2799.916
4737	e2	7	TRANSPORTING	2799.916	2810.398
4738	e2	7	SETUP	2810.398	2821.105
4739	e2	7	LOADING	2821.105	2831.722
4740	e2	7	BUSY	2831.722	2841.75
4741	e2	7	UNLOADING	2841.75	2852.342
4742	e2	7	TRANSPORTING	2852.342	2862.415
4743	e2	7	SETUP	2862.415	2873.095
4744	e2	7	LOADING	2873.095	2883.375
4745	e2	7	BUSY	2883.375	2941.697
4746	e2	7	UNLOADING	2941.697	2952.546
4747	e2	7	TRANSPORTING	2952.546	2962.9
4748	e2	7	SETUP	2962.9	2973.58
4749	e2	7	LOADING	2973.58	2983.872
4750	e2	7	BUSY	2983.872	3043.693
4751	e2	7	UNLOADING	3043.693	3054.437
4752	e2	7	TRANSPORTING	3054.437	3064.86
4753	e2	7	SETUP	3064.86	3075.54
4754	e2	7	LOADING	3075.54	3085.811
4755	e2	7	BUSY	3085.811	3144.825
4756	e2	7	UNLOADING	3144.825	3155.712
4757	e2	7	TRANSPORTING	3155.712	3165.756
4758	e2	7	SETUP	3165.756	3176.436
4759	e2	7	LOADING	3176.436	3187.298
4760	e2	7	BUSY	3187.298	3247.259
4761	e2	7	UNLOADING	3247.259	3257.321
4762	e2	7	TRANSPORTING	3257.321	3268.085
4763	e2	7	SETUP	3268.085	3278.765
4764	e2	7	LOADING	3278.765	3289.764
4765	e2	7	BUSY	3289.764	3345.105
4766	e2	7	UNLOADING	3345.105	3355.691
4767	e2	7	TRANSPORTING	3355.691	3366.258
4768	e2	7	SETUP	3366.258	3376.938
4769	e2	7	LOADING	3376.938	3387.845
4770	e2	7	BUSY	3387.845	3444.201
4771	e2	7	UNLOADING	3444.201	3454.45
4772	e2	7	TRANSPORTING	3454.45	3465.157
4773	e2	7	SETUP	3465.157	3475.836
4774	e2	7	LOADING	3475.836	3486.444
4775	e2	7	BUSY	3486.444	3543.179
4776	e2	7	UNLOADING	3543.179	3553.203
4777	e2	7	TRANSPORTING	3553.203	3563.654
4778	e2	7	SETUP	3563.654	3574.118
4779	e2	7	LOADING	3574.118	3584.295
4780	e2	7	BUSY	3584.295	3594.971
4781	e2	7	UNLOADING	3594.971	3605.687
4782	e2	7	TRANSPORTING	3605.687	3616.43
4783	e2	7	SETUP	3616.43	3626.894
4784	e2	7	LOADING	3626.894	3637.484
4785	e2	7	BUSY	3637.484	3648.128
4786	e2	7	UNLOADING	3648.128	3658.238
4787	e2	7	TRANSPORTING	3658.238	3669.013
4788	e2	7	SETUP	3669.013	3679.477
4789	e2	7	LOADING	3679.477	3690.358
4790	e2	7	BUSY	3690.358	3700.988
4791	e2	7	UNLOADING	3700.988	3711.917
4792	e2	7	TRANSPORTING	3711.917	3722.113
4793	e2	7	SETUP	3722.113	3732.271
4794	e2	7	LOADING	3732.271	3742.313
4795	e2	7	BUSY	3742.313	3799.396
4796	e2	7	UNLOADING	3799.396	3810.182
4797	e2	7	TRANSPORTING	3810.182	3820.895
4798	e2	7	SETUP	3820.895	3831.657
4799	e2	7	LOADING	3831.657	3841.687
4800	e2	7	BUSY	3841.687	3852.004
4801	e2	7	UNLOADING	3852.004	3862.671
4802	e2	7	TRANSPORTING	3862.671	3873.097
4803	e2	7	SETUP	3873.097	3883.86
4804	e2	7	LOADING	3883.86	3894.603
4805	e2	7	BUSY	3894.603	3904.969
4806	e2	7	UNLOADING	3904.969	3915.732
4807	e2	7	TRANSPORTING	3915.732	3926.055
4808	e2	7	SETUP	3926.055	3936.817
4809	e2	7	LOADING	3936.817	3947.296
4810	e2	7	BUSY	3947.296	3957.427
4811	e2	7	UNLOADING	3957.427	3967.459
4812	e2	7	TRANSPORTING	3967.459	3977.903
4813	e2	7	IDLE	3977.903	4214.66
4814	e2	7	SETUP	4214.66	4225.422
4815	e2	7	LOADING	4225.422	4236.141
4816	e2	7	BUSY	4236.141	4246.919
4817	e2	7	UNLOADING	4246.919	4257.207
4818	e2	7	TRANSPORTING	4257.207	4267.988
4819	e2	7	SETUP	4267.988	4278.75
4820	e2	7	LOADING	4278.75	4289.747
4821	e2	7	BUSY	4289.747	4299.986
4822	e2	7	UNLOADING	4299.986	4310.431
4823	e2	7	TRANSPORTING	4310.431	4320.561
4824	e2	7	SETUP	4320.561	4331.323
4825	e2	7	LOADING	4331.323	4341.98
4826	e2	7	BUSY	4341.98	4352.552
4827	e2	7	UNLOADING	4352.552	4363.108
4828	e2	7	TRANSPORTING	4363.108	4373.358
4829	a1	8	LOADING	0	21.462
4830	a1	8	BUSY	21.462	255.689
4831	a1	8	UNLOADING	255.689	299.448
4832	a1	8	TRANSPORTING	299.448	301.507
4833	a1	8	IDLE	301.507	630.928
4834	a1	8	LOADING	630.928	651.242
4835	a1	8	BUSY	651.242	909.806
4836	a1	8	UNLOADING	909.806	952.782
4837	a1	8	TRANSPORTING	952.782	954.823
4838	a1	8	IDLE	954.823	2481.095
4839	b1	8	IDLE	0	24
4840	b1	8	LOADING	24	45.462
4841	b1	8	BUSY	45.462	279.689
4842	b1	8	UNLOADING	279.689	323.448
4843	b1	8	TRANSPORTING	323.448	325.507
4844	b1	8	IDLE	325.507	630.928
4845	b1	8	LOADING	630.928	651.242
4846	b1	8	BUSY	651.242	909.806
4847	b1	8	UNLOADING	909.806	952.782
4848	b1	8	TRANSPORTING	952.782	954.823
4849	b1	8	IDLE	954.823	2481.095
4850	c1	8	IDLE	0	301.507
4851	c1	8	LOADING	301.507	317.603
4852	c1	8	BUSY	317.603	348.833
4853	c1	8	UNLOADING	348.833	364.145
4854	c1	8	TRANSPORTING	364.145	366.212
4855	c1	8	IDLE	366.212	466.715
4856	c1	8	LOADING	466.715	483.167
4857	c1	8	BUSY	483.167	513.185
4858	c1	8	UNLOADING	513.185	529.631
4859	c1	8	TRANSPORTING	529.631	531.819
4860	c1	8	IDLE	531.819	564.031
4861	c1	8	LOADING	564.031	580.452
4862	c1	8	BUSY	580.452	613.263
4863	c1	8	UNLOADING	613.263	628.859
4864	c1	8	TRANSPORTING	628.859	630.928
4865	c1	8	IDLE	630.928	2481.095
4866	d1	8	IDLE	0	325.507
4867	d1	8	LOADING	325.507	341.603
4868	d1	8	BUSY	341.603	372.833
4869	d1	8	UNLOADING	372.833	388.145
4870	d1	8	TRANSPORTING	388.145	390.212
4871	d1	8	IDLE	390.212	2481.095
4872	e1	8	IDLE	0	366.212
4873	e1	8	SETUP	366.212	378.704
4874	e1	8	LOADING	378.704	388.911
4875	e1	8	BUSY	388.911	445.741
4876	e1	8	UNLOADING	445.741	456.709
4877	e1	8	TRANSPORTING	456.709	466.715
4878	e1	8	LOADING	466.715	477.679
4879	e1	8	BUSY	477.679	537.848
4880	e1	8	UNLOADING	537.848	548.795
4881	e1	8	TRANSPORTING	548.795	559.732
4882	e1	8	IDLE	559.732	954.823
4883	e1	8	SETUP	954.823	967.24
4884	e1	8	LOADING	967.24	977.534
4885	e1	8	BUSY	977.534	988.04
4886	e1	8	UNLOADING	988.04	998.156
4887	e1	8	TRANSPORTING	998.156	1008.927
4888	e1	8	SETUP	1008.927	1014.005
4889	e1	8	LOADING	1014.005	1024.383
4890	e1	8	BUSY	1024.383	1034.523
4891	e1	8	UNLOADING	1034.523	1045.218
4892	e1	8	TRANSPORTING	1045.218	1056.023
4893	e1	8	IDLE	1056.023	2481.095
4894	f1	8	IDLE	0	366.212
4895	f1	8	SETUP	366.212	378.704
4896	f1	8	LOADING	378.704	388.911
4897	f1	8	BUSY	388.911	445.741
4898	f1	8	UNLOADING	445.741	456.709
4899	f1	8	TRANSPORTING	456.709	466.715
4900	f1	8	LOADING	466.715	477.679
4901	f1	8	BUSY	477.679	537.848
4902	f1	8	UNLOADING	537.848	548.795
4903	f1	8	TRANSPORTING	548.795	559.732
4904	f1	8	IDLE	559.732	954.823
4905	f1	8	SETUP	954.823	967.24
4906	f1	8	LOADING	967.24	977.534
4907	f1	8	BUSY	977.534	988.04
4908	f1	8	UNLOADING	988.04	998.156
4909	f1	8	TRANSPORTING	998.156	1008.927
4910	f1	8	SETUP	1008.927	1014.005
4911	f1	8	LOADING	1014.005	1024.383
4912	f1	8	BUSY	1024.383	1034.523
4913	f1	8	UNLOADING	1034.523	1045.218
4914	f1	8	TRANSPORTING	1045.218	1056.023
4915	f1	8	IDLE	1056.023	2481.095
4916	g1	8	IDLE	0	366.212
4917	g1	8	SETUP	366.212	378.704
4918	g1	8	LOADING	378.704	388.911
4919	g1	8	BUSY	388.911	445.741
4920	g1	8	UNLOADING	445.741	456.709
4921	g1	8	TRANSPORTING	456.709	466.715
4922	g1	8	SETUP	466.715	472.185
4923	g1	8	LOADING	472.185	483.132
4924	g1	8	BUSY	483.132	543.286
4925	g1	8	UNLOADING	543.286	553.683
4926	g1	8	TRANSPORTING	553.683	564.031
4927	g1	8	IDLE	564.031	954.823
4928	g1	8	SETUP	954.823	967.43
4929	g1	8	LOADING	967.43	977.546
4930	g1	8	BUSY	977.546	988.317
4931	g1	8	UNLOADING	988.317	998.977
4932	g1	8	TRANSPORTING	998.977	1009.134
4933	g1	8	SETUP	1009.134	1014.203
4934	g1	8	LOADING	1014.203	1024.898
4935	g1	8	BUSY	1024.898	1035.704
4936	g1	8	UNLOADING	1035.704	1045.709
4937	g1	8	TRANSPORTING	1045.709	1056.232
4938	g1	8	IDLE	1056.232	2481.095
4939	a2	8	IDLE	0	1009.134
4940	a2	8	LOADING	1009.134	1030.595
4941	a2	8	BUSY	1030.595	1264.822
4942	a2	8	UNLOADING	1264.822	1308.582
4943	a2	8	TRANSPORTING	1308.582	1310.64
4944	a2	8	IDLE	1310.64	1731.313
4945	a2	8	LOADING	1731.313	1751.626
4946	a2	8	BUSY	1751.626	2010.19
4947	a2	8	UNLOADING	2010.19	2053.166
4948	a2	8	TRANSPORTING	2053.166	2055.207
4949	a2	8	IDLE	2055.207	2481.095
4950	b2	8	IDLE	0	1056.232
4951	b2	8	LOADING	1056.232	1077.693
4952	b2	8	BUSY	1077.693	1311.92
4953	b2	8	UNLOADING	1311.92	1355.68
4954	b2	8	TRANSPORTING	1355.68	1357.739
4955	b2	8	IDLE	1357.739	2014.826
4956	b2	8	LOADING	2014.826	2035.14
4957	b2	8	BUSY	2035.14	2293.704
4958	b2	8	UNLOADING	2293.704	2336.68
4959	b2	8	TRANSPORTING	2336.68	2338.72
4960	b2	8	IDLE	2338.72	2481.095
4961	c2	8	IDLE	0	1310.64
4962	c2	8	LOADING	1310.64	1326.737
4963	c2	8	BUSY	1326.737	1357.967
4964	c2	8	UNLOADING	1357.967	1373.278
4965	c2	8	TRANSPORTING	1373.278	1375.345
4966	c2	8	IDLE	1375.345	1666.209
4967	c2	8	LOADING	1666.209	1682.661
4968	c2	8	BUSY	1682.661	1712.679
4969	c2	8	UNLOADING	1712.679	1729.125
4970	c2	8	TRANSPORTING	1729.125	1731.313
4971	c2	8	IDLE	1731.313	1947.929
4972	c2	8	LOADING	1947.929	1964.35
4973	c2	8	BUSY	1964.35	1997.161
4974	c2	8	UNLOADING	1997.161	2012.757
4975	c2	8	TRANSPORTING	2012.757	2014.826
4976	c2	8	IDLE	2014.826	2481.095
4977	d2	8	IDLE	0	1357.739
4978	d2	8	LOADING	1357.739	1373.835
4979	d2	8	BUSY	1373.835	1405.065
4980	d2	8	UNLOADING	1405.065	1420.377
4981	d2	8	TRANSPORTING	1420.377	1422.443
4982	d2	8	IDLE	1422.443	2481.095
4983	e2	8	IDLE	0	1375.345
4984	e2	8	SETUP	1375.345	1387.837
4985	e2	8	LOADING	1387.837	1398.045
4986	e2	8	BUSY	1398.045	1454.875
4987	e2	8	UNLOADING	1454.875	1465.843
4988	e2	8	TRANSPORTING	1465.843	1475.849
4989	e2	8	SETUP	1475.849	1481.319
4990	e2	8	LOADING	1481.319	1492.266
4991	e2	8	BUSY	1492.266	1552.42
4992	e2	8	UNLOADING	1552.42	1562.817
4993	e2	8	TRANSPORTING	1562.817	1573.164
4994	e2	8	SETUP	1573.164	1578.634
4995	e2	8	LOADING	1578.634	1589.141
4996	e2	8	BUSY	1589.141	1644.779
4997	e2	8	UNLOADING	1644.779	1655.549
4998	e2	8	TRANSPORTING	1655.549	1666.209
4999	e2	8	SETUP	1666.209	1671.398
5000	e2	8	LOADING	1671.398	1681.538
5001	e2	8	BUSY	1681.538	1740.36
5002	e2	8	UNLOADING	1740.36	1751.165
5003	e2	8	TRANSPORTING	1751.165	1761.17
5004	e2	8	SETUP	1761.17	1766.36
5005	e2	8	LOADING	1766.36	1777.104
5006	e2	8	BUSY	1777.104	1832.885
5007	e2	8	UNLOADING	1832.885	1843.366
5008	e2	8	TRANSPORTING	1843.366	1853.911
5009	e2	8	SETUP	1853.911	1859.1
5010	e2	8	LOADING	1859.1	1869.305
5011	e2	8	BUSY	1869.305	1927.733
5012	e2	8	UNLOADING	1927.733	1937.918
5013	e2	8	TRANSPORTING	1937.918	1947.929
5014	e2	8	IDLE	1947.929	2055.207
5015	e2	8	SETUP	2055.207	2067.421
5016	e2	8	LOADING	2067.421	2077.961
5017	e2	8	BUSY	2077.961	2088.935
5018	e2	8	UNLOADING	2088.935	2099.18
5019	e2	8	TRANSPORTING	2099.18	2109.575
5020	e2	8	SETUP	2109.575	2114.791
5021	e2	8	LOADING	2114.791	2125.024
5022	e2	8	BUSY	2125.024	2135.914
5023	e2	8	UNLOADING	2135.914	2145.952
5024	e2	8	TRANSPORTING	2145.952	2156.545
5025	e2	8	SETUP	2156.545	2161.761
5026	e2	8	LOADING	2161.761	2171.88
5027	e2	8	BUSY	2171.88	2182.533
5028	e2	8	UNLOADING	2182.533	2193.517
5029	e2	8	TRANSPORTING	2193.517	2203.724
5030	e2	8	IDLE	2203.724	2338.72
5031	e2	8	SETUP	2338.72	2343.952
5032	e2	8	LOADING	2343.952	2354.286
5033	e2	8	BUSY	2354.286	2364.729
5034	e2	8	UNLOADING	2364.729	2375.233
5035	e2	8	TRANSPORTING	2375.233	2386.232
5036	e2	8	SETUP	2386.232	2391.464
5037	e2	8	LOADING	2391.464	2402.373
5038	e2	8	BUSY	2402.373	2412.881
5039	e2	8	UNLOADING	2412.881	2423.372
5040	e2	8	TRANSPORTING	2423.372	2433.801
5041	e2	8	SETUP	2433.801	2439.033
5042	e2	8	LOADING	2439.033	2449.75
5043	e2	8	BUSY	2449.75	2460.713
5044	e2	8	UNLOADING	2460.713	2470.922
5045	e2	8	TRANSPORTING	2470.922	2481.095
5046	a1	9	IDLE	0	8
5047	a1	9	LOADING	8	29.462
5048	a1	9	BUSY	29.462	263.689
5049	a1	9	UNLOADING	263.689	307.448
5050	a1	9	TRANSPORTING	307.448	309.507
5051	a1	9	LOADING	309.507	329.82
5052	a1	9	BUSY	329.82	563.33
5053	a1	9	UNLOADING	563.33	606.306
5054	a1	9	TRANSPORTING	606.306	608.347
5055	a1	9	LOADING	608.347	628.703
5056	a1	9	BUSY	628.703	908.536
5057	a1	9	UNLOADING	908.536	949.468
5058	a1	9	TRANSPORTING	949.468	951.492
5059	a1	9	LOADING	951.492	972.419
5060	a1	9	BUSY	972.419	1238.721
5061	a1	9	UNLOADING	1238.721	1280.752
5062	a1	9	TRANSPORTING	1280.752	1282.944
5063	a1	9	LOADING	1282.944	1304.12
5064	a1	9	BUSY	1304.12	1576.944
5065	a1	9	UNLOADING	1576.944	1620.877
5066	a1	9	TRANSPORTING	1620.877	1622.878
5067	a1	9	LOADING	1622.878	1644.325
5068	a1	9	BUSY	1644.325	1880.789
5069	a1	9	UNLOADING	1880.789	1923.257
5070	a1	9	TRANSPORTING	1923.257	1925.375
5071	a1	9	LOADING	1925.375	1946.583
5072	a1	9	BUSY	1946.583	2190.7
5073	a1	9	UNLOADING	2190.7	2232.393
5074	a1	9	TRANSPORTING	2232.393	2234.401
5075	a1	9	LOADING	2234.401	2255.929
5076	a1	9	BUSY	2255.929	2536.408
5077	a1	9	UNLOADING	2536.408	2580.037
5078	a1	9	TRANSPORTING	2580.037	2582.159
5079	a1	9	LOADING	2582.159	2603.087
5080	a1	9	BUSY	2603.087	2875.328
5081	a1	9	UNLOADING	2875.328	2917.904
5082	a1	9	TRANSPORTING	2917.904	2920.03
5083	a1	9	LOADING	2920.03	2940.114
5084	a1	9	BUSY	2940.114	3173.633
5085	a1	9	UNLOADING	3173.633	3214.9
5086	a1	9	TRANSPORTING	3214.9	3216.973
5087	a1	9	IDLE	3216.973	3422.788
5088	a1	9	LOADING	3422.788	3443.05
5089	a1	9	BUSY	3443.05	3709.384
5090	a1	9	UNLOADING	3709.384	3752.509
5091	a1	9	TRANSPORTING	3752.509	3754.535
5092	a1	9	LOADING	3754.535	3775.036
5093	a1	9	BUSY	3775.036	4048.492
5094	a1	9	UNLOADING	4048.492	4091.81
5095	a1	9	TRANSPORTING	4091.81	4093.998
5096	a1	9	IDLE	4093.998	6924.349
5097	b1	9	IDLE	0	24
5098	b1	9	LOADING	24	45.462
5099	b1	9	BUSY	45.462	279.689
5100	b1	9	UNLOADING	279.689	323.448
5101	b1	9	TRANSPORTING	323.448	325.507
5102	b1	9	LOADING	325.507	345.82
5103	b1	9	BUSY	345.82	579.33
5104	b1	9	UNLOADING	579.33	622.306
5105	b1	9	TRANSPORTING	622.306	624.347
5106	b1	9	LOADING	624.347	644.703
5107	b1	9	BUSY	644.703	881.862
5108	b1	9	UNLOADING	881.862	922.794
5109	b1	9	TRANSPORTING	922.794	924.818
5110	b1	9	LOADING	924.818	945.745
5111	b1	9	BUSY	945.745	1212.047
5112	b1	9	UNLOADING	1212.047	1254.078
5113	b1	9	TRANSPORTING	1254.078	1256.27
5114	b1	9	LOADING	1256.27	1277.446
5115	b1	9	BUSY	1277.446	1550.27
5116	b1	9	UNLOADING	1550.27	1594.203
5117	b1	9	TRANSPORTING	1594.203	1596.205
5118	b1	9	LOADING	1596.205	1617.651
5119	b1	9	BUSY	1617.651	1854.115
5120	b1	9	UNLOADING	1854.115	1896.583
5121	b1	9	TRANSPORTING	1896.583	1898.701
5122	b1	9	LOADING	1898.701	1919.909
5123	b1	9	BUSY	1919.909	2164.026
5124	b1	9	UNLOADING	2164.026	2205.719
5125	b1	9	TRANSPORTING	2205.719	2207.728
5126	b1	9	LOADING	2207.728	2229.255
5127	b1	9	BUSY	2229.255	2509.734
5128	b1	9	UNLOADING	2509.734	2553.364
5129	b1	9	TRANSPORTING	2553.364	2555.485
5130	b1	9	LOADING	2555.485	2576.413
5131	b1	9	BUSY	2576.413	2848.654
5132	b1	9	UNLOADING	2848.654	2891.23
5133	b1	9	TRANSPORTING	2891.23	2893.356
5134	b1	9	LOADING	2893.356	2913.44
5135	b1	9	BUSY	2913.44	3146.959
5136	b1	9	UNLOADING	3146.959	3188.226
5137	b1	9	TRANSPORTING	3188.226	3190.299
5138	b1	9	LOADING	3190.299	3210.561
5139	b1	9	BUSY	3210.561	3436.277
5140	b1	9	UNLOADING	3436.277	3479.402
5141	b1	9	TRANSPORTING	3479.402	3481.428
5142	b1	9	IDLE	3481.428	3510.3
5143	b1	9	LOADING	3510.3	3530.801
5144	b1	9	BUSY	3530.801	3804.257
5145	b1	9	UNLOADING	3804.257	3847.575
5146	b1	9	TRANSPORTING	3847.575	3849.763
5147	b1	9	IDLE	3849.763	6924.349
5148	c1	9	IDLE	0	309.507
5149	c1	9	LOADING	309.507	325.603
5150	c1	9	BUSY	325.603	356.833
5151	c1	9	UNLOADING	356.833	372.145
5152	c1	9	TRANSPORTING	372.145	374.212
5153	c1	9	IDLE	374.212	474.715
5154	c1	9	LOADING	474.715	491.167
5155	c1	9	BUSY	491.167	521.185
5156	c1	9	UNLOADING	521.185	537.631
5157	c1	9	TRANSPORTING	537.631	539.819
5158	c1	9	IDLE	539.819	572.031
5159	c1	9	LOADING	572.031	588.452
5160	c1	9	BUSY	588.452	621.263
5161	c1	9	UNLOADING	621.263	636.859
5162	c1	9	TRANSPORTING	636.859	638.928
5163	c1	9	LOADING	638.928	654.369
5164	c1	9	BUSY	654.369	685.889
5165	c1	9	UNLOADING	685.889	701.063
5166	c1	9	TRANSPORTING	701.063	703.217
5167	c1	9	IDLE	703.217	768.874
5168	c1	9	LOADING	768.874	784.864
5169	c1	9	BUSY	784.864	815.334
5170	c1	9	UNLOADING	815.334	830.902
5171	c1	9	TRANSPORTING	830.902	832.929
5172	c1	9	IDLE	832.929	860.316
5173	c1	9	LOADING	860.316	876.358
5174	c1	9	BUSY	876.358	908.774
5175	c1	9	UNLOADING	908.774	923.781
5176	c1	9	TRANSPORTING	923.781	925.886
5177	c1	9	IDLE	925.886	1106.038
5178	c1	9	LOADING	1106.038	1122.154
5179	c1	9	BUSY	1122.154	1152.58
5180	c1	9	UNLOADING	1152.58	1168.303
5181	c1	9	TRANSPORTING	1168.303	1170.412
5182	c1	9	IDLE	1170.412	1898.701
5183	c1	9	LOADING	1898.701	1914.567
5184	c1	9	BUSY	1914.567	1945.181
5185	c1	9	UNLOADING	1945.181	1961.117
5186	c1	9	TRANSPORTING	1961.117	1963.153
5187	c1	9	IDLE	1963.153	2068.224
5188	c1	9	LOADING	2068.224	2083.24
5189	c1	9	BUSY	2083.24	2113.723
5190	c1	9	UNLOADING	2113.723	2128.99
5191	c1	9	TRANSPORTING	2128.99	2131.098
5192	c1	9	IDLE	2131.098	2162.273
5193	c1	9	LOADING	2162.273	2178.733
5194	c1	9	BUSY	2178.733	2209.47
5195	c1	9	UNLOADING	2209.47	2225.061
5196	c1	9	TRANSPORTING	2225.061	2227.105
5197	c1	9	IDLE	2227.105	2234.401
5198	c1	9	LOADING	2234.401	2250.049
5199	c1	9	BUSY	2250.049	2280.749
5200	c1	9	UNLOADING	2280.749	2297.084
5201	c1	9	TRANSPORTING	2297.084	2299.091
5202	c1	9	IDLE	2299.091	2366.85
5203	c1	9	LOADING	2366.85	2382.739
5204	c1	9	BUSY	2382.739	2414.704
5205	c1	9	UNLOADING	2414.704	2429.884
5206	c1	9	TRANSPORTING	2429.884	2432.015
5207	c1	9	IDLE	2432.015	2454.708
5208	c1	9	LOADING	2454.708	2471.184
5209	c1	9	BUSY	2471.184	2501.804
5210	c1	9	UNLOADING	2501.804	2517.366
5211	c1	9	TRANSPORTING	2517.366	2519.459
5212	c1	9	IDLE	2519.459	3190.299
5213	c1	9	LOADING	3190.299	3205.799
5214	c1	9	BUSY	3205.799	3237.129
5215	c1	9	UNLOADING	3237.129	3252.885
5216	c1	9	TRANSPORTING	3252.885	3255.085
5217	c1	9	IDLE	3255.085	3356.254
5218	c1	9	LOADING	3356.254	3372.199
5219	c1	9	BUSY	3372.199	3404.928
5220	c1	9	UNLOADING	3404.928	3420.69
5221	c1	9	TRANSPORTING	3420.69	3422.788
5222	c1	9	IDLE	3422.788	3445.464
5223	c1	9	LOADING	3445.464	3461.108
5224	c1	9	BUSY	3461.108	3492.032
5225	c1	9	UNLOADING	3492.032	3508.108
5226	c1	9	TRANSPORTING	3508.108	3510.3
5227	c1	9	IDLE	3510.3	3642.381
5228	c1	9	LOADING	3642.381	3657.695
5229	c1	9	BUSY	3657.695	3688.213
5230	c1	9	UNLOADING	3688.213	3704.037
5231	c1	9	TRANSPORTING	3704.037	3706.148
5232	c1	9	IDLE	3706.148	6924.349
5233	d1	9	IDLE	0	325.507
5234	d1	9	LOADING	325.507	341.603
5235	d1	9	BUSY	341.603	372.833
5236	d1	9	UNLOADING	372.833	388.145
5237	d1	9	TRANSPORTING	388.145	390.212
5238	d1	9	IDLE	390.212	608.347
5239	d1	9	LOADING	608.347	624.798
5240	d1	9	BUSY	624.798	654.817
5241	d1	9	UNLOADING	654.817	671.262
5242	d1	9	TRANSPORTING	671.262	673.45
5243	d1	9	IDLE	673.45	924.818
5244	d1	9	LOADING	924.818	941.239
5245	d1	9	BUSY	941.239	974.05
5246	d1	9	UNLOADING	974.05	989.646
5247	d1	9	TRANSPORTING	989.646	991.716
5248	d1	9	IDLE	991.716	1925.375
5249	d1	9	LOADING	1925.375	1940.816
5250	d1	9	BUSY	1940.816	1972.335
5251	d1	9	UNLOADING	1972.335	1987.509
5252	d1	9	TRANSPORTING	1987.509	1989.664
5253	d1	9	IDLE	1989.664	2207.728
5254	d1	9	LOADING	2207.728	2223.717
5255	d1	9	BUSY	2223.717	2254.188
5256	d1	9	UNLOADING	2254.188	2269.755
5257	d1	9	TRANSPORTING	2269.755	2271.783
5258	d1	9	IDLE	2271.783	3216.973
5259	d1	9	LOADING	3216.973	3233.015
5260	d1	9	BUSY	3233.015	3265.431
5261	d1	9	UNLOADING	3265.431	3280.438
5262	d1	9	TRANSPORTING	3280.438	3282.543
5263	d1	9	IDLE	3282.543	3481.428
5264	d1	9	LOADING	3481.428	3497.544
5265	d1	9	BUSY	3497.544	3527.97
5266	d1	9	UNLOADING	3527.97	3543.693
5267	d1	9	TRANSPORTING	3543.693	3545.802
5268	d1	9	IDLE	3545.802	6924.349
5269	e1	9	IDLE	0	374.212
5270	e1	9	SETUP	374.212	386.704
5271	e1	9	LOADING	386.704	396.911
5272	e1	9	BUSY	396.911	453.741
5273	e1	9	UNLOADING	453.741	464.709
5274	e1	9	TRANSPORTING	464.709	474.715
5275	e1	9	SETUP	474.715	480.185
5276	e1	9	LOADING	480.185	491.132
5277	e1	9	BUSY	491.132	551.286
5278	e1	9	UNLOADING	551.286	561.683
5279	e1	9	TRANSPORTING	561.683	572.031
5280	e1	9	IDLE	572.031	673.45
5281	e1	9	LOADING	673.45	683.744
5282	e1	9	BUSY	683.744	741.53
5283	e1	9	UNLOADING	741.53	751.646
5284	e1	9	TRANSPORTING	751.646	762.417
5285	e1	9	LOADING	762.417	773.076
5286	e1	9	BUSY	773.076	828.939
5287	e1	9	UNLOADING	828.939	839.317
5288	e1	9	TRANSPORTING	839.317	849.457
5289	e1	9	IDLE	849.457	951.492
5290	e1	9	SETUP	951.492	964.459
5291	e1	9	LOADING	964.459	974.464
5292	e1	9	BUSY	974.464	984.987
5293	e1	9	UNLOADING	984.987	995.731
5294	e1	9	TRANSPORTING	995.731	1005.873
5295	e1	9	SETUP	1005.873	1018.526
5296	e1	9	LOADING	1018.526	1029.103
5297	e1	9	BUSY	1029.103	1085.23
5298	e1	9	UNLOADING	1085.23	1095.854
5299	e1	9	TRANSPORTING	1095.854	1106.038
5300	e1	9	IDLE	1106.038	1256.27
5301	e1	9	SETUP	1256.27	1266.431
5302	e1	9	LOADING	1266.431	1276.609
5303	e1	9	BUSY	1276.609	1287.15
5304	e1	9	UNLOADING	1287.15	1298.124
5305	e1	9	TRANSPORTING	1298.124	1308.369
5306	e1	9	LOADING	1308.369	1318.763
5307	e1	9	BUSY	1318.763	1328.981
5308	e1	9	UNLOADING	1328.981	1339.413
5309	e1	9	TRANSPORTING	1339.413	1349.646
5310	e1	9	IDLE	1349.646	1596.205
5311	e1	9	LOADING	1596.205	1607.095
5312	e1	9	BUSY	1607.095	1617.133
5313	e1	9	UNLOADING	1617.133	1627.725
5314	e1	9	TRANSPORTING	1627.725	1638.38
5315	e1	9	SETUP	1638.38	1643.707
5316	e1	9	LOADING	1643.707	1654.691
5317	e1	9	BUSY	1654.691	1664.898
5318	e1	9	UNLOADING	1664.898	1675.272
5319	e1	9	TRANSPORTING	1675.272	1685.736
5320	e1	9	IDLE	1685.736	1963.153
5321	e1	9	SETUP	1963.153	1975.685
5322	e1	9	LOADING	1975.685	1986.189
5323	e1	9	BUSY	1986.189	2046.684
5324	e1	9	UNLOADING	2046.684	2057.314
5325	e1	9	TRANSPORTING	2057.314	2068.224
5326	e1	9	SETUP	2068.224	2073.47
5327	e1	9	LOADING	2073.47	2083.898
5328	e1	9	BUSY	2083.898	2140.593
5329	e1	9	UNLOADING	2140.593	2151.31
5330	e1	9	TRANSPORTING	2151.31	2162.273
5331	e1	9	IDLE	2162.273	2271.783
5332	e1	9	SETUP	2271.783	2276.869
5333	e1	9	LOADING	2276.869	2287.418
5334	e1	9	BUSY	2287.418	2345.473
5335	e1	9	UNLOADING	2345.473	2356.061
5336	e1	9	TRANSPORTING	2356.061	2366.85
5337	e1	9	LOADING	2366.85	2377.549
5338	e1	9	BUSY	2377.549	2433.675
5339	e1	9	UNLOADING	2433.675	2443.93
5340	e1	9	TRANSPORTING	2443.93	2454.708
5341	e1	9	IDLE	2454.708	2555.485
5342	e1	9	SETUP	2555.485	2568.665
5343	e1	9	LOADING	2568.665	2579.468
5344	e1	9	BUSY	2579.468	2590.305
5345	e1	9	UNLOADING	2590.305	2600.468
5346	e1	9	TRANSPORTING	2600.468	2611.105
5347	e1	9	SETUP	2611.105	2616.421
5348	e1	9	LOADING	2616.421	2626.629
5349	e1	9	BUSY	2626.629	2637.509
5350	e1	9	UNLOADING	2637.509	2648.216
5351	e1	9	TRANSPORTING	2648.216	2658.94
5352	e1	9	IDLE	2658.94	2893.356
5353	e1	9	LOADING	2893.356	2903.865
5354	e1	9	BUSY	2903.865	2914.853
5355	e1	9	UNLOADING	2914.853	2925.006
5356	e1	9	TRANSPORTING	2925.006	2935.716
5357	e1	9	SETUP	2935.716	2940.778
5358	e1	9	LOADING	2940.778	2951.395
5359	e1	9	BUSY	2951.395	2961.877
5360	e1	9	UNLOADING	2961.877	2971.977
5361	e1	9	TRANSPORTING	2971.977	2982.594
5362	e1	9	IDLE	2982.594	3255.085
5363	e1	9	SETUP	3255.085	3267.795
5364	e1	9	LOADING	3267.795	3277.868
5365	e1	9	BUSY	3277.868	3333.275
5366	e1	9	UNLOADING	3333.275	3343.955
5367	e1	9	TRANSPORTING	3343.955	3354.235
5368	e1	9	LOADING	3354.235	3364.839
5369	e1	9	BUSY	3364.839	3424.512
5370	e1	9	UNLOADING	3424.512	3434.866
5371	e1	9	TRANSPORTING	3434.866	3445.464
5372	e1	9	IDLE	3445.464	3545.802
5373	e1	9	LOADING	3545.802	3556.094
5374	e1	9	BUSY	3556.094	3615.914
5375	e1	9	UNLOADING	3615.914	3626.658
5376	e1	9	TRANSPORTING	3626.658	3637.082
5377	e1	9	IDLE	3637.082	3754.535
5378	e1	9	SETUP	3754.535	3764.807
5379	e1	9	LOADING	3764.807	3775.536
5380	e1	9	BUSY	3775.536	3786.423
5381	e1	9	UNLOADING	3786.423	3796.467
5382	e1	9	TRANSPORTING	3796.467	3806.925
5383	e1	9	IDLE	3806.925	3849.763
5384	e1	9	LOADING	3849.763	3860.625
5385	e1	9	BUSY	3860.625	3871.527
5386	e1	9	UNLOADING	3871.527	3881.59
5387	e1	9	TRANSPORTING	3881.59	3892.354
5388	e1	9	IDLE	3892.354	4093.998
5389	e1	9	LOADING	4093.998	4104.426
5390	e1	9	BUSY	4104.426	4115.425
5391	e1	9	UNLOADING	4115.425	4125.487
5392	e1	9	TRANSPORTING	4125.487	4136.073
5393	e1	9	IDLE	4136.073	6924.349
5394	f1	9	IDLE	0	374.212
5395	f1	9	SETUP	374.212	386.704
5396	f1	9	LOADING	386.704	396.911
5397	f1	9	BUSY	396.911	453.741
5398	f1	9	UNLOADING	453.741	464.709
5399	f1	9	TRANSPORTING	464.709	474.715
5400	f1	9	SETUP	474.715	480.185
5401	f1	9	LOADING	480.185	491.132
5402	f1	9	BUSY	491.132	551.286
5403	f1	9	UNLOADING	551.286	561.683
5404	f1	9	TRANSPORTING	561.683	572.031
5405	f1	9	IDLE	572.031	673.45
5406	f1	9	SETUP	673.45	678.704
5407	f1	9	LOADING	678.704	688.82
5408	f1	9	BUSY	688.82	748.057
5409	f1	9	UNLOADING	748.057	758.717
5410	f1	9	TRANSPORTING	758.717	768.874
5411	f1	9	LOADING	768.874	779.252
5412	f1	9	BUSY	779.252	835.021
5413	f1	9	UNLOADING	835.021	845.716
5414	f1	9	TRANSPORTING	845.716	856.521
5415	f1	9	IDLE	856.521	951.492
5416	f1	9	SETUP	951.492	962.015
5417	f1	9	LOADING	962.015	972.759
5418	f1	9	BUSY	972.759	982.901
5419	f1	9	UNLOADING	982.901	993.383
5420	f1	9	TRANSPORTING	993.383	1003.928
5421	f1	9	SETUP	1003.928	1016.174
5422	f1	9	LOADING	1016.174	1026.797
5423	f1	9	BUSY	1026.797	1082.813
5424	f1	9	UNLOADING	1082.813	1092.824
5425	f1	9	TRANSPORTING	1092.824	1102.985
5426	f1	9	IDLE	1102.985	1256.27
5427	f1	9	SETUP	1256.27	1268.919
5428	f1	9	LOADING	1268.919	1279.892
5429	f1	9	BUSY	1279.892	1290.138
5430	f1	9	UNLOADING	1290.138	1300.532
5431	f1	9	TRANSPORTING	1300.532	1310.75
5432	f1	9	SETUP	1310.75	1315.867
5433	f1	9	LOADING	1315.867	1326.757
5434	f1	9	BUSY	1326.757	1336.795
5435	f1	9	UNLOADING	1336.795	1347.387
5436	f1	9	TRANSPORTING	1347.387	1358.042
5437	f1	9	IDLE	1358.042	1596.205
5438	f1	9	SETUP	1596.205	1601.531
5439	f1	9	LOADING	1601.531	1612.515
5440	f1	9	BUSY	1612.515	1622.722
5441	f1	9	UNLOADING	1622.722	1633.097
5442	f1	9	TRANSPORTING	1633.097	1643.56
5443	f1	9	LOADING	1643.56	1653.894
5444	f1	9	BUSY	1653.894	1664.337
5445	f1	9	UNLOADING	1664.337	1674.841
5446	f1	9	TRANSPORTING	1674.841	1685.84
5447	f1	9	IDLE	1685.84	1963.153
5448	f1	9	SETUP	1963.153	1976.245
5449	f1	9	LOADING	1976.245	1986.753
5450	f1	9	BUSY	1986.753	2044.456
5451	f1	9	UNLOADING	2044.456	2054.884
5452	f1	9	TRANSPORTING	2054.884	2065.192
5453	f1	9	SETUP	2065.192	2070.674
5454	f1	9	LOADING	2070.674	2080.883
5455	f1	9	BUSY	2080.883	2136.833
5456	f1	9	UNLOADING	2136.833	2147.382
5457	f1	9	TRANSPORTING	2147.382	2157.937
5458	f1	9	IDLE	2157.937	2271.783
5459	f1	9	LOADING	2271.783	2282.371
5460	f1	9	BUSY	2282.371	2341.711
5461	f1	9	UNLOADING	2341.711	2352.41
5462	f1	9	TRANSPORTING	2352.41	2362.615
5463	f1	9	LOADING	2362.615	2372.87
5464	f1	9	BUSY	2372.87	2432.148
5465	f1	9	UNLOADING	2432.148	2442.373
5466	f1	9	TRANSPORTING	2442.373	2453.357
5467	f1	9	IDLE	2453.357	2555.485
5468	f1	9	SETUP	2555.485	2566.321
5469	f1	9	LOADING	2566.321	2576.484
5470	f1	9	BUSY	2576.484	2587.122
5471	f1	9	UNLOADING	2587.122	2597.131
5472	f1	9	TRANSPORTING	2597.131	2607.762
5473	f1	9	LOADING	2607.762	2617.97
5474	f1	9	BUSY	2617.97	2628.85
5475	f1	9	UNLOADING	2628.85	2639.557
5476	f1	9	TRANSPORTING	2639.557	2650.281
5477	f1	9	IDLE	2650.281	2893.356
5478	f1	9	LOADING	2893.356	2903.865
5479	f1	9	BUSY	2903.865	2914.853
5480	f1	9	UNLOADING	2914.853	2925.006
5481	f1	9	TRANSPORTING	2925.006	2935.716
5482	f1	9	LOADING	2935.716	2946.54
5483	f1	9	BUSY	2946.54	2956.664
5484	f1	9	UNLOADING	2956.664	2967.281
5485	f1	9	TRANSPORTING	2967.281	2977.763
5486	f1	9	IDLE	2977.763	3255.085
5487	f1	9	SETUP	3255.085	3267.826
5488	f1	9	LOADING	3267.826	3277.854
5489	f1	9	BUSY	3277.854	3336.107
5490	f1	9	UNLOADING	3336.107	3346.18
5491	f1	9	TRANSPORTING	3346.18	3356.254
5492	f1	9	LOADING	3356.254	3366.934
5493	f1	9	BUSY	3366.934	3423.474
5494	f1	9	UNLOADING	3423.474	3434.078
5495	f1	9	TRANSPORTING	3434.078	3444.927
5496	f1	9	IDLE	3444.927	3545.802
5497	f1	9	SETUP	3545.802	3551.101
5498	f1	9	LOADING	3551.101	3561.393
5499	f1	9	BUSY	3561.393	3621.214
5500	f1	9	UNLOADING	3621.214	3631.958
5501	f1	9	TRANSPORTING	3631.958	3642.381
5502	f1	9	IDLE	3642.381	3754.535
5503	f1	9	SETUP	3754.535	3764.807
5504	f1	9	LOADING	3764.807	3775.536
5505	f1	9	BUSY	3775.536	3786.423
5506	f1	9	UNLOADING	3786.423	3796.467
5507	f1	9	TRANSPORTING	3796.467	3806.925
5508	f1	9	IDLE	3806.925	3849.763
5509	f1	9	SETUP	3849.763	3855.214
5510	f1	9	LOADING	3855.214	3865.276
5511	f1	9	BUSY	3865.276	3876.04
5512	f1	9	UNLOADING	3876.04	3886.468
5513	f1	9	TRANSPORTING	3886.468	3897.467
5514	f1	9	IDLE	3897.467	4093.998
5515	f1	9	SETUP	4093.998	4099.291
5516	f1	9	LOADING	4099.291	4109.858
5517	f1	9	BUSY	4109.858	4120.52
5518	f1	9	UNLOADING	4120.52	4131.428
5519	f1	9	TRANSPORTING	4131.428	4141.674
5520	f1	9	IDLE	4141.674	6924.349
5521	g1	9	IDLE	0	374.212
5522	g1	9	SETUP	374.212	386.704
5523	g1	9	LOADING	386.704	396.911
5524	g1	9	BUSY	396.911	453.741
5525	g1	9	UNLOADING	453.741	464.709
5526	g1	9	TRANSPORTING	464.709	474.715
5527	g1	9	LOADING	474.715	485.679
5528	g1	9	BUSY	485.679	545.848
5529	g1	9	UNLOADING	545.848	556.795
5530	g1	9	TRANSPORTING	556.795	567.732
5531	g1	9	IDLE	567.732	673.45
5532	g1	9	SETUP	673.45	678.624
5533	g1	9	LOADING	678.624	688.918
5534	g1	9	BUSY	688.918	746.704
5535	g1	9	UNLOADING	746.704	756.82
5536	g1	9	TRANSPORTING	756.82	767.59
5537	g1	9	SETUP	767.59	772.669
5538	g1	9	LOADING	772.669	783.047
5539	g1	9	BUSY	783.047	838.816
5540	g1	9	UNLOADING	838.816	849.511
5541	g1	9	TRANSPORTING	849.511	860.316
5542	g1	9	IDLE	860.316	951.492
5543	g1	9	SETUP	951.492	962.015
5544	g1	9	LOADING	962.015	972.759
5545	g1	9	BUSY	972.759	982.901
5546	g1	9	UNLOADING	982.901	993.383
5547	g1	9	TRANSPORTING	993.383	1003.928
5548	g1	9	SETUP	1003.928	1014.133
5549	g1	9	LOADING	1014.133	1024.756
5550	g1	9	BUSY	1024.756	1080.772
5551	g1	9	UNLOADING	1080.772	1090.783
5552	g1	9	TRANSPORTING	1090.783	1100.944
5553	g1	9	IDLE	1100.944	1256.27
5554	g1	9	SETUP	1256.27	1268.919
5555	g1	9	LOADING	1268.919	1279.892
5556	g1	9	BUSY	1279.892	1290.138
5557	g1	9	UNLOADING	1290.138	1300.532
5558	g1	9	TRANSPORTING	1300.532	1310.75
5559	g1	9	SETUP	1310.75	1315.867
5560	g1	9	LOADING	1315.867	1326.757
5561	g1	9	BUSY	1326.757	1336.795
5562	g1	9	UNLOADING	1336.795	1347.387
5563	g1	9	TRANSPORTING	1347.387	1358.042
5564	g1	9	IDLE	1358.042	1596.205
5565	g1	9	LOADING	1596.205	1606.324
5566	g1	9	BUSY	1606.324	1616.977
5567	g1	9	UNLOADING	1616.977	1627.961
5568	g1	9	TRANSPORTING	1627.961	1638.168
5569	g1	9	LOADING	1638.168	1648.543
5570	g1	9	BUSY	1648.543	1659.006
5571	g1	9	UNLOADING	1659.006	1669.34
5572	g1	9	TRANSPORTING	1669.34	1679.783
5573	g1	9	IDLE	1679.783	1963.153
5574	g1	9	SETUP	1963.153	1974.152
5575	g1	9	LOADING	1974.152	1984.783
5576	g1	9	BUSY	1984.783	2044.786
5577	g1	9	UNLOADING	2044.786	2055.293
5578	g1	9	TRANSPORTING	2055.293	2065.785
5579	g1	9	LOADING	2065.785	2076.213
5580	g1	9	BUSY	2076.213	2132.908
5581	g1	9	UNLOADING	2132.908	2143.625
5582	g1	9	TRANSPORTING	2143.625	2154.588
5583	g1	9	IDLE	2154.588	2271.783
5584	g1	9	LOADING	2271.783	2281.992
5585	g1	9	BUSY	2281.992	2337.942
5586	g1	9	UNLOADING	2337.942	2348.491
5587	g1	9	TRANSPORTING	2348.491	2359.046
5588	g1	9	SETUP	2359.046	2364.441
5589	g1	9	LOADING	2364.441	2375.14
5590	g1	9	BUSY	2375.14	2431.266
5591	g1	9	UNLOADING	2431.266	2441.52
5592	g1	9	TRANSPORTING	2441.52	2452.298
5593	g1	9	IDLE	2452.298	2555.485
5594	g1	9	SETUP	2555.485	2568.665
5595	g1	9	LOADING	2568.665	2579.468
5596	g1	9	BUSY	2579.468	2590.305
5597	g1	9	UNLOADING	2590.305	2600.468
5598	g1	9	TRANSPORTING	2600.468	2611.105
5599	g1	9	SETUP	2611.105	2616.421
5600	g1	9	LOADING	2616.421	2626.629
5601	g1	9	BUSY	2626.629	2637.509
5602	g1	9	UNLOADING	2637.509	2648.216
5603	g1	9	TRANSPORTING	2648.216	2658.94
5604	g1	9	IDLE	2658.94	2893.356
5605	g1	9	SETUP	2893.356	2898.85
5606	g1	9	LOADING	2898.85	2909.003
5607	g1	9	BUSY	2909.003	2919.713
5608	g1	9	UNLOADING	2919.713	2930.537
5609	g1	9	TRANSPORTING	2930.537	2940.661
5610	g1	9	LOADING	2940.661	2951.278
5611	g1	9	BUSY	2951.278	2961.76
5612	g1	9	UNLOADING	2961.76	2971.86
5613	g1	9	TRANSPORTING	2971.86	2982.477
5614	g1	9	IDLE	2982.477	3255.085
5615	g1	9	SETUP	3255.085	3265.676
5616	g1	9	LOADING	3265.676	3275.749
5617	g1	9	BUSY	3275.749	3331.157
5618	g1	9	UNLOADING	3331.157	3341.837
5619	g1	9	TRANSPORTING	3341.837	3352.117
5620	g1	9	LOADING	3352.117	3362.721
5621	g1	9	BUSY	3362.721	3422.394
5622	g1	9	UNLOADING	3422.394	3432.747
5623	g1	9	TRANSPORTING	3432.747	3443.346
5624	g1	9	IDLE	3443.346	3545.802
5625	g1	9	LOADING	3545.802	3556.094
5626	g1	9	BUSY	3556.094	3615.914
5627	g1	9	UNLOADING	3615.914	3626.658
5628	g1	9	TRANSPORTING	3626.658	3637.082
5629	g1	9	IDLE	3637.082	3754.535
5630	g1	9	SETUP	3754.535	3766.861
5631	g1	9	LOADING	3766.861	3777.591
5632	g1	9	BUSY	3777.591	3788.477
5633	g1	9	UNLOADING	3788.477	3798.521
5634	g1	9	TRANSPORTING	3798.521	3808.979
5635	g1	9	IDLE	3808.979	3849.763
5636	g1	9	SETUP	3849.763	3855.214
5637	g1	9	LOADING	3855.214	3865.276
5638	g1	9	BUSY	3865.276	3876.04
5639	g1	9	UNLOADING	3876.04	3886.468
5640	g1	9	TRANSPORTING	3886.468	3897.467
5641	g1	9	IDLE	3897.467	4093.998
5642	g1	9	LOADING	4093.998	4104.06
5643	g1	9	BUSY	4104.06	4114.646
5644	g1	9	UNLOADING	4114.646	4125.213
5645	g1	9	TRANSPORTING	4125.213	4135.875
5646	g1	9	IDLE	4135.875	6924.349
5647	a2	9	IDLE	0	1005.873
5648	a2	9	LOADING	1005.873	1027.334
5649	a2	9	BUSY	1027.334	1261.561
5650	a2	9	UNLOADING	1261.561	1305.321
5651	a2	9	TRANSPORTING	1305.321	1307.38
5652	a2	9	IDLE	1307.38	1310.75
5653	a2	9	LOADING	1310.75	1331.064
5654	a2	9	BUSY	1331.064	1564.573
5655	a2	9	UNLOADING	1564.573	1607.549
5656	a2	9	TRANSPORTING	1607.549	1609.59
5657	a2	9	IDLE	1609.59	1643.56
5658	a2	9	LOADING	1643.56	1663.916
5659	a2	9	BUSY	1663.916	1901.075
5660	a2	9	UNLOADING	1901.075	1942.008
5661	a2	9	TRANSPORTING	1942.008	1944.032
5662	a2	9	LOADING	1944.032	1964.958
5663	a2	9	BUSY	1964.958	2231.26
5664	a2	9	UNLOADING	2231.26	2273.291
5665	a2	9	TRANSPORTING	2273.291	2275.483
5666	a2	9	IDLE	2275.483	2306.43
5667	a2	9	LOADING	2306.43	2327.605
5668	a2	9	BUSY	2327.605	2600.43
5669	a2	9	UNLOADING	2600.43	2644.362
5670	a2	9	TRANSPORTING	2644.362	2646.364
5671	a2	9	IDLE	2646.364	2658.94
5672	a2	9	LOADING	2658.94	2680.386
5673	a2	9	BUSY	2680.386	2916.85
5674	a2	9	UNLOADING	2916.85	2959.318
5675	a2	9	TRANSPORTING	2959.318	2961.436
5676	a2	9	IDLE	2961.436	2982.594
5677	a2	9	LOADING	2982.594	3003.802
5678	a2	9	BUSY	3003.802	3247.919
5679	a2	9	UNLOADING	3247.919	3289.612
5680	a2	9	TRANSPORTING	3289.612	3291.621
5681	a2	9	IDLE	3291.621	3338.16
5682	a2	9	LOADING	3338.16	3359.688
5683	a2	9	BUSY	3359.688	3640.167
5684	a2	9	UNLOADING	3640.167	3683.796
5685	a2	9	TRANSPORTING	3683.796	3685.918
5686	a2	9	IDLE	3685.918	3808.979
5687	a2	9	LOADING	3808.979	3829.906
5688	a2	9	BUSY	3829.906	4058.894
5689	a2	9	UNLOADING	4058.894	4101.47
5690	a2	9	TRANSPORTING	4101.47	4103.597
5691	a2	9	IDLE	4103.597	4141.674
5692	a2	9	LOADING	4141.674	4161.758
5693	a2	9	BUSY	4161.758	4395.278
5694	a2	9	UNLOADING	4395.278	4436.544
5695	a2	9	TRANSPORTING	4436.544	4438.617
5696	a2	9	IDLE	4438.617	4633.159
5697	a2	9	LOADING	4633.159	4653.422
5698	a2	9	BUSY	4653.422	4919.755
5699	a2	9	UNLOADING	4919.755	4962.881
5700	a2	9	TRANSPORTING	4962.881	4964.907
5701	a2	9	IDLE	4964.907	5072.661
5702	a2	9	LOADING	5072.661	5093.162
5703	a2	9	BUSY	5093.162	5366.617
5704	a2	9	UNLOADING	5366.617	5409.936
5705	a2	9	TRANSPORTING	5409.936	5412.124
5706	a2	9	IDLE	5412.124	5529.162
5707	a2	9	LOADING	5529.162	5550.876
5708	a2	9	BUSY	5550.876	5815.789
5709	a2	9	UNLOADING	5815.789	5858.226
5710	a2	9	TRANSPORTING	5858.226	5860.249
5711	a2	9	IDLE	5860.249	5985.431
5712	a2	9	LOADING	5985.431	6006.621
5713	a2	9	BUSY	6006.621	6274.751
5714	a2	9	UNLOADING	6274.751	6317.086
5715	a2	9	TRANSPORTING	6317.086	6319.175
5716	a2	9	IDLE	6319.175	6448.715
5717	a2	9	LOADING	6448.715	6470.347
5718	a2	9	BUSY	6470.347	6736.909
5719	a2	9	UNLOADING	6736.909	6779.693
5720	a2	9	TRANSPORTING	6779.693	6781.71
5721	a2	9	IDLE	6781.71	6924.349
5722	b2	9	IDLE	0	1358.042
5723	b2	9	LOADING	1358.042	1379.504
5724	b2	9	BUSY	1379.504	1613.731
5725	b2	9	UNLOADING	1613.731	1657.49
5726	b2	9	TRANSPORTING	1657.49	1659.549
5727	b2	9	IDLE	1659.549	1685.84
5728	b2	9	LOADING	1685.84	1706.153
5729	b2	9	BUSY	1706.153	1939.663
5730	b2	9	UNLOADING	1939.663	1982.639
5731	b2	9	TRANSPORTING	1982.639	1984.68
5732	b2	9	IDLE	1984.68	2019.938
5733	b2	9	LOADING	2019.938	2040.294
5734	b2	9	BUSY	2040.294	2320.127
5735	b2	9	UNLOADING	2320.127	2361.059
5736	b2	9	TRANSPORTING	2361.059	2363.083
5737	b2	9	IDLE	2363.083	2611.105
5738	b2	9	LOADING	2611.105	2632.032
5739	b2	9	BUSY	2632.032	2864.538
5740	b2	9	UNLOADING	2864.538	2906.569
5741	b2	9	TRANSPORTING	2906.569	2908.761
5742	b2	9	IDLE	2908.761	2940.661
5743	b2	9	LOADING	2940.661	2961.837
5744	b2	9	BUSY	2961.837	3204.593
5745	b2	9	UNLOADING	3204.593	3248.526
5746	b2	9	TRANSPORTING	3248.526	3250.528
5747	b2	9	LOADING	3250.528	3271.974
5748	b2	9	BUSY	3271.974	3552.145
5749	b2	9	UNLOADING	3552.145	3594.613
5750	b2	9	TRANSPORTING	3594.613	3596.732
5751	b2	9	IDLE	3596.732	3621.064
5752	b2	9	LOADING	3621.064	3642.272
5753	b2	9	BUSY	3642.272	3906.295
5754	b2	9	UNLOADING	3906.295	3947.988
5755	b2	9	TRANSPORTING	3947.988	3949.996
5756	b2	9	LOADING	3949.996	3971.524
5757	b2	9	BUSY	3971.524	4206.147
5758	b2	9	UNLOADING	4206.147	4249.776
5759	b2	9	TRANSPORTING	4249.776	4251.898
5760	b2	9	IDLE	4251.898	4349.65
5761	b2	9	LOADING	4349.65	4370.577
5762	b2	9	BUSY	4370.577	4642.818
5763	b2	9	UNLOADING	4642.818	4685.394
5764	b2	9	TRANSPORTING	4685.394	4687.52
5765	b2	9	IDLE	4687.52	6924.349
5766	c2	9	IDLE	0	1307.38
5767	c2	9	LOADING	1307.38	1323.476
5768	c2	9	BUSY	1323.476	1354.706
5769	c2	9	UNLOADING	1354.706	1370.018
5770	c2	9	TRANSPORTING	1370.018	1372.084
5771	c2	9	IDLE	1372.084	1609.59
5772	c2	9	LOADING	1609.59	1626.042
5773	c2	9	BUSY	1626.042	1656.06
5774	c2	9	UNLOADING	1656.06	1672.506
5775	c2	9	TRANSPORTING	1672.506	1674.694
5776	c2	9	LOADING	1674.694	1691.114
5777	c2	9	BUSY	1691.114	1723.926
5778	c2	9	UNLOADING	1723.926	1739.521
5779	c2	9	TRANSPORTING	1739.521	1741.591
5780	c2	9	IDLE	1741.591	1944.032
5781	c2	9	LOADING	1944.032	1959.473
5782	c2	9	BUSY	1959.473	1990.992
5783	c2	9	UNLOADING	1990.992	2006.166
5784	c2	9	TRANSPORTING	2006.166	2008.32
5785	c2	9	LOADING	2008.32	2024.31
5786	c2	9	BUSY	2024.31	2054.78
5787	c2	9	UNLOADING	2054.78	2070.348
5788	c2	9	TRANSPORTING	2070.348	2072.376
5789	c2	9	IDLE	2072.376	2240.859
5790	c2	9	LOADING	2240.859	2256.902
5791	c2	9	BUSY	2256.902	2289.317
5792	c2	9	UNLOADING	2289.317	2304.325
5793	c2	9	TRANSPORTING	2304.325	2306.43
5794	c2	9	IDLE	2306.43	2908.761
5795	c2	9	LOADING	2908.761	2924.877
5796	c2	9	BUSY	2924.877	2955.303
5797	c2	9	UNLOADING	2955.303	2971.026
5798	c2	9	TRANSPORTING	2971.026	2973.135
5799	c2	9	IDLE	2973.135	2982.982
5800	c2	9	LOADING	2982.982	2998.847
5801	c2	9	BUSY	2998.847	3029.462
5802	c2	9	UNLOADING	3029.462	3045.397
5803	c2	9	TRANSPORTING	3045.397	3047.434
5804	c2	9	IDLE	3047.434	3250.528
5805	c2	9	LOADING	3250.528	3265.544
5806	c2	9	BUSY	3265.544	3296.027
5807	c2	9	UNLOADING	3296.027	3311.294
5808	c2	9	TRANSPORTING	3311.294	3313.402
5809	c2	9	LOADING	3313.402	3329.863
5810	c2	9	BUSY	3329.863	3360.599
5811	c2	9	UNLOADING	3360.599	3376.191
5812	c2	9	TRANSPORTING	3376.191	3378.234
5813	c2	9	IDLE	3378.234	3556.374
5814	c2	9	LOADING	3556.374	3572.022
5815	c2	9	BUSY	3572.022	3602.722
5816	c2	9	UNLOADING	3602.722	3619.057
5817	c2	9	TRANSPORTING	3619.057	3621.064
5818	c2	9	IDLE	3621.064	4103.597
5819	c2	9	LOADING	4103.597	4119.485
5820	c2	9	BUSY	4119.485	4151.451
5821	c2	9	UNLOADING	4151.451	4166.63
5822	c2	9	TRANSPORTING	4166.63	4168.761
5823	c2	9	IDLE	4168.761	4251.898
5824	c2	9	LOADING	4251.898	4268.374
5825	c2	9	BUSY	4268.374	4298.995
5826	c2	9	UNLOADING	4298.995	4314.557
5827	c2	9	TRANSPORTING	4314.557	4316.649
5828	c2	9	IDLE	4316.649	4438.617
5829	c2	9	LOADING	4438.617	4454.118
5830	c2	9	BUSY	4454.118	4485.447
5831	c2	9	UNLOADING	4485.447	4501.203
5832	c2	9	TRANSPORTING	4501.203	4503.403
5833	c2	9	IDLE	4503.403	4566.625
5834	c2	9	LOADING	4566.625	4582.571
5835	c2	9	BUSY	4582.571	4615.3
5836	c2	9	UNLOADING	4615.3	4631.061
5837	c2	9	TRANSPORTING	4631.061	4633.159
5838	c2	9	IDLE	4633.159	5007.825
5839	c2	9	LOADING	5007.825	5023.468
5840	c2	9	BUSY	5023.468	5054.393
5841	c2	9	UNLOADING	5054.393	5070.469
5842	c2	9	TRANSPORTING	5070.469	5072.661
5843	c2	9	IDLE	5072.661	5465.396
5844	c2	9	LOADING	5465.396	5480.71
5845	c2	9	BUSY	5480.71	5511.228
5846	c2	9	UNLOADING	5511.228	5527.051
5847	c2	9	TRANSPORTING	5527.051	5529.162
5848	c2	9	IDLE	5529.162	5919.093
5849	c2	9	LOADING	5919.093	5934.974
5850	c2	9	BUSY	5934.974	5967.342
5851	c2	9	UNLOADING	5967.342	5983.39
5852	c2	9	TRANSPORTING	5983.39	5985.431
5853	c2	9	IDLE	5985.431	6383.465
5854	c2	9	LOADING	6383.465	6398.847
5855	c2	9	BUSY	6398.847	6431.181
5856	c2	9	UNLOADING	6431.181	6446.519
5857	c2	9	TRANSPORTING	6446.519	6448.715
5858	c2	9	IDLE	6448.715	6924.349
5859	d2	9	IDLE	0	1659.549
5860	d2	9	LOADING	1659.549	1675.646
5861	d2	9	BUSY	1675.646	1706.876
5862	d2	9	UNLOADING	1706.876	1722.187
5863	d2	9	TRANSPORTING	1722.187	1724.254
5864	d2	9	IDLE	1724.254	1954.834
5865	d2	9	LOADING	1954.834	1971.286
5866	d2	9	BUSY	1971.286	2001.304
5867	d2	9	UNLOADING	2001.304	2017.75
5868	d2	9	TRANSPORTING	2017.75	2019.938
5869	d2	9	IDLE	2019.938	2961.436
5870	d2	9	LOADING	2961.436	2977.857
5871	d2	9	BUSY	2977.857	3010.668
5872	d2	9	UNLOADING	3010.668	3026.264
5873	d2	9	TRANSPORTING	3026.264	3028.333
5874	d2	9	IDLE	3028.333	3273.872
5875	d2	9	LOADING	3273.872	3289.313
5876	d2	9	BUSY	3289.313	3320.832
5877	d2	9	UNLOADING	3320.832	3336.006
5878	d2	9	TRANSPORTING	3336.006	3338.16
5879	d2	9	IDLE	3338.16	4285.594
5880	d2	9	LOADING	4285.594	4301.584
5881	d2	9	BUSY	4301.584	4332.054
5882	d2	9	UNLOADING	4332.054	4347.622
5883	d2	9	TRANSPORTING	4347.622	4349.65
5884	d2	9	IDLE	4349.65	6924.349
5885	e2	9	IDLE	0	1372.084
5886	e2	9	SETUP	1372.084	1384.576
5887	e2	9	LOADING	1384.576	1394.784
5888	e2	9	BUSY	1394.784	1451.614
5889	e2	9	UNLOADING	1451.614	1462.582
5890	e2	9	TRANSPORTING	1462.582	1472.588
5891	e2	9	SETUP	1472.588	1485.08
5892	e2	9	LOADING	1485.08	1496.02
5893	e2	9	BUSY	1496.02	1556.229
5894	e2	9	UNLOADING	1556.229	1567.166
5895	e2	9	TRANSPORTING	1567.166	1577.564
5896	e2	9	SETUP	1577.564	1582.711
5897	e2	9	LOADING	1582.711	1593.217
5898	e2	9	BUSY	1593.217	1648.855
5899	e2	9	UNLOADING	1648.855	1659.626
5900	e2	9	TRANSPORTING	1659.626	1670.285
5901	e2	9	IDLE	1670.285	1674.694
5902	e2	9	SETUP	1674.694	1679.883
5903	e2	9	LOADING	1679.883	1690.022
5904	e2	9	BUSY	1690.022	1748.845
5905	e2	9	UNLOADING	1748.845	1759.65
5906	e2	9	TRANSPORTING	1759.65	1769.655
5907	e2	9	SETUP	1769.655	1775.027
5908	e2	9	LOADING	1775.027	1785.169
5909	e2	9	BUSY	1785.169	1842.818
5910	e2	9	UNLOADING	1842.818	1853.363
5911	e2	9	TRANSPORTING	1853.363	1863.94
5912	e2	9	SETUP	1863.94	1869.252
5913	e2	9	LOADING	1869.252	1879.436
5914	e2	9	BUSY	1879.436	1934.495
5915	e2	9	UNLOADING	1934.495	1944.656
5916	e2	9	TRANSPORTING	1944.656	1954.834
5917	e2	9	SETUP	1954.834	1960.146
5918	e2	9	LOADING	1960.146	1971.12
5919	e2	9	BUSY	1971.12	2027.47
5920	e2	9	UNLOADING	2027.47	2037.864
5921	e2	9	TRANSPORTING	2037.864	2048.082
5922	e2	9	SETUP	2048.082	2053.393
5923	e2	9	LOADING	2053.393	2063.627
5924	e2	9	BUSY	2063.627	2123.521
5925	e2	9	UNLOADING	2123.521	2133.559
5926	e2	9	TRANSPORTING	2133.559	2144.152
5927	e2	9	SETUP	2144.152	2149.212
5928	e2	9	LOADING	2149.212	2159.864
5929	e2	9	BUSY	2159.864	2220.278
5930	e2	9	UNLOADING	2220.278	2230.485
5931	e2	9	TRANSPORTING	2230.485	2240.859
5932	e2	9	SETUP	2240.859	2246.026
5933	e2	9	LOADING	2246.026	2256.469
5934	e2	9	BUSY	2256.469	2314.242
5935	e2	9	UNLOADING	2314.242	2325.241
5936	e2	9	TRANSPORTING	2325.241	2335.872
5937	e2	9	SETUP	2335.872	2346.379
5938	e2	9	LOADING	2346.379	2356.871
5939	e2	9	BUSY	2356.871	2367.299
5940	e2	9	UNLOADING	2367.299	2377.607
5941	e2	9	TRANSPORTING	2377.607	2388.325
5942	e2	9	SETUP	2388.325	2398.832
5943	e2	9	LOADING	2398.832	2409.042
5944	e2	9	BUSY	2409.042	2419.215
5945	e2	9	UNLOADING	2419.215	2429.764
5946	e2	9	TRANSPORTING	2429.764	2440.319
5947	e2	9	SETUP	2440.319	2445.714
5948	e2	9	LOADING	2445.714	2456.413
5949	e2	9	BUSY	2456.413	2466.617
5950	e2	9	UNLOADING	2466.617	2476.872
5951	e2	9	TRANSPORTING	2476.872	2487.65
5952	e2	9	SETUP	2487.65	2493.142
5953	e2	9	LOADING	2493.142	2503.945
5954	e2	9	BUSY	2503.945	2514.782
5955	e2	9	UNLOADING	2514.782	2524.945
5956	e2	9	TRANSPORTING	2524.945	2535.582
5957	e2	9	SETUP	2535.582	2540.898
5958	e2	9	LOADING	2540.898	2551.106
5959	e2	9	BUSY	2551.106	2561.986
5960	e2	9	UNLOADING	2561.986	2572.693
5961	e2	9	TRANSPORTING	2572.693	2583.417
5962	e2	9	SETUP	2583.417	2588.91
5963	e2	9	LOADING	2588.91	2599.063
5964	e2	9	BUSY	2599.063	2609.774
5965	e2	9	UNLOADING	2609.774	2620.598
5966	e2	9	TRANSPORTING	2620.598	2630.722
5967	e2	9	SETUP	2630.722	2641.203
5968	e2	9	LOADING	2641.203	2651.303
5969	e2	9	BUSY	2651.303	2709.697
5970	e2	9	UNLOADING	2709.697	2719.726
5971	e2	9	TRANSPORTING	2719.726	2730.317
5972	e2	9	SETUP	2730.317	2740.391
5973	e2	9	LOADING	2740.391	2751.071
5974	e2	9	BUSY	2751.071	2761.351
5975	e2	9	UNLOADING	2761.351	2771.955
5976	e2	9	TRANSPORTING	2771.955	2782.805
5977	e2	9	SETUP	2782.805	2792.879
5978	e2	9	LOADING	2792.879	2803.477
5979	e2	9	BUSY	2803.477	2813.769
5980	e2	9	UNLOADING	2813.769	2824.646
5981	e2	9	TRANSPORTING	2824.646	2835.39
5982	e2	9	SETUP	2835.39	2840.578
5983	e2	9	LOADING	2840.578	2850.849
5984	e2	9	BUSY	2850.849	2861.579
5985	e2	9	UNLOADING	2861.579	2872.466
5986	e2	9	TRANSPORTING	2872.466	2882.51
5987	e2	9	SETUP	2882.51	2895.545
5988	e2	9	LOADING	2895.545	2906.446
5989	e2	9	BUSY	2906.446	2961.79
5990	e2	9	UNLOADING	2961.79	2972.554
5991	e2	9	TRANSPORTING	2972.554	2982.982
5992	e2	9	SETUP	2982.982	2996.017
5993	e2	9	LOADING	2996.017	3006.078
5994	e2	9	BUSY	3006.078	3064.303
5995	e2	9	UNLOADING	3064.303	3074.871
5996	e2	9	TRANSPORTING	3074.871	3085.533
5997	e2	9	SETUP	3085.533	3090.656
5998	e2	9	LOADING	3090.656	3100.904
5999	e2	9	BUSY	3100.904	3159.792
6000	e2	9	UNLOADING	3159.792	3170.13
6001	e2	9	TRANSPORTING	3170.13	3180.737
6002	e2	9	SETUP	3180.737	3185.749
6003	e2	9	LOADING	3185.749	3196.2
6004	e2	9	BUSY	3196.2	3253.231
6005	e2	9	UNLOADING	3253.231	3263.694
6006	e2	9	TRANSPORTING	3263.694	3273.872
6007	e2	9	SETUP	3273.872	3278.884
6008	e2	9	LOADING	3278.884	3289.599
6009	e2	9	BUSY	3289.599	3348.688
6010	e2	9	UNLOADING	3348.688	3359.617
6011	e2	9	TRANSPORTING	3359.617	3370.207
6012	e2	9	SETUP	3370.207	3375.262
6013	e2	9	LOADING	3375.262	3386.037
6014	e2	9	BUSY	3386.037	3442.722
6015	e2	9	UNLOADING	3442.722	3453.603
6016	e2	9	TRANSPORTING	3453.603	3464.233
6017	e2	9	SETUP	3464.233	3469.332
6018	e2	9	LOADING	3469.332	3480.086
6019	e2	9	BUSY	3480.086	3535.953
6020	e2	9	UNLOADING	3535.953	3545.996
6021	e2	9	TRANSPORTING	3545.996	3556.374
6022	e2	9	SETUP	3556.374	3561.473
6023	e2	9	LOADING	3561.473	3572.185
6024	e2	9	BUSY	3572.185	3627.792
6025	e2	9	UNLOADING	3627.792	3638.554
6026	e2	9	TRANSPORTING	3638.554	3648.584
6027	e2	9	SETUP	3648.584	3659.251
6028	e2	9	LOADING	3659.251	3669.678
6029	e2	9	BUSY	3669.678	3680.078
6030	e2	9	UNLOADING	3680.078	3690.822
6031	e2	9	TRANSPORTING	3690.822	3701.187
6032	e2	9	SETUP	3701.187	3711.854
6033	e2	9	LOADING	3711.854	3722.177
6034	e2	9	BUSY	3722.177	3732.69
6035	e2	9	UNLOADING	3732.69	3743.168
6036	e2	9	TRANSPORTING	3743.168	3753.3
6037	e2	9	SETUP	3753.3	3763.967
6038	e2	9	LOADING	3763.967	3774.411
6039	e2	9	BUSY	3774.411	3785.103
6040	e2	9	UNLOADING	3785.103	3795.822
6041	e2	9	TRANSPORTING	3795.822	3806.6
6042	e2	9	SETUP	3806.6	3817.267
6043	e2	9	LOADING	3817.267	3828.048
6044	e2	9	BUSY	3828.048	3839.014
6045	e2	9	UNLOADING	3839.014	3850.011
6046	e2	9	TRANSPORTING	3850.011	3860.25
6047	e2	9	SETUP	3860.25	3865.315
6048	e2	9	LOADING	3865.315	3875.549
6049	e2	9	BUSY	3875.549	3886.206
6050	e2	9	UNLOADING	3886.206	3896.778
6051	e2	9	TRANSPORTING	3896.778	3907.334
6052	e2	9	SETUP	3907.334	3912.794
6053	e2	9	LOADING	3912.794	3923.518
6054	e2	9	BUSY	3923.518	3934.295
6055	e2	9	UNLOADING	3934.295	3944.537
6056	e2	9	TRANSPORTING	3944.537	3954.713
6057	e2	9	SETUP	3954.713	3960.173
6058	e2	9	LOADING	3960.173	3971.002
6059	e2	9	BUSY	3971.002	3981.604
6060	e2	9	UNLOADING	3981.604	3992.242
6061	e2	9	TRANSPORTING	3992.242	4002.546
6062	e2	9	SETUP	4002.546	4008.015
6063	e2	9	LOADING	4008.015	4018.281
6064	e2	9	BUSY	4018.281	4028.51
6065	e2	9	UNLOADING	4028.51	4038.814
6066	e2	9	TRANSPORTING	4038.814	4049.186
6067	e2	9	SETUP	4049.186	4054.59
6068	e2	9	LOADING	4054.59	4064.978
6069	e2	9	BUSY	4064.978	4075.244
6070	e2	9	UNLOADING	4075.244	4085.276
6071	e2	9	TRANSPORTING	4085.276	4095.946
6072	e2	9	SETUP	4095.946	4106.555
6073	e2	9	LOADING	4106.555	4116.734
6074	e2	9	BUSY	4116.734	4171.897
6075	e2	9	UNLOADING	4171.897	4182.605
6076	e2	9	TRANSPORTING	4182.605	4192.883
6077	e2	9	SETUP	4192.883	4198.228
6078	e2	9	LOADING	4198.228	4208.577
6079	e2	9	BUSY	4208.577	4264.832
6080	e2	9	UNLOADING	4264.832	4275
6081	e2	9	TRANSPORTING	4275	4285.594
6082	e2	9	SETUP	4285.594	4290.852
6083	e2	9	LOADING	4290.852	4301.201
6084	e2	9	BUSY	4301.201	4356.493
6085	e2	9	UNLOADING	4356.493	4367.099
6086	e2	9	TRANSPORTING	4367.099	4377.78
6087	e2	9	SETUP	4377.78	4383.038
6088	e2	9	LOADING	4383.038	4393.408
6089	e2	9	BUSY	4393.408	4453.611
6090	e2	9	UNLOADING	4453.611	4464.297
6091	e2	9	TRANSPORTING	4464.297	4474.522
6092	e2	9	SETUP	4474.522	4479.779
6093	e2	9	LOADING	4479.779	4490.487
6094	e2	9	BUSY	4490.487	4545.651
6095	e2	9	UNLOADING	4545.651	4556.309
6096	e2	9	TRANSPORTING	4556.309	4566.625
6097	e2	9	SETUP	4566.625	4571.883
6098	e2	9	LOADING	4571.883	4582.038
6099	e2	9	BUSY	4582.038	4639.532
6100	e2	9	UNLOADING	4639.532	4649.852
6101	e2	9	TRANSPORTING	4649.852	4660.401
6102	e2	9	SETUP	4660.401	4665.659
6103	e2	9	LOADING	4665.659	4675.974
6104	e2	9	BUSY	4675.974	4734.803
6105	e2	9	UNLOADING	4734.803	4744.898
6106	e2	9	TRANSPORTING	4744.898	4755.857
6107	e2	9	SETUP	4755.857	4765.88
6108	e2	9	LOADING	4765.88	4775.965
6109	e2	9	BUSY	4775.965	4786.017
6110	e2	9	UNLOADING	4786.017	4796.487
6111	e2	9	TRANSPORTING	4796.487	4807.307
6112	e2	9	SETUP	4807.307	4817.33
6113	e2	9	LOADING	4817.33	4827.68
6114	e2	9	BUSY	4827.68	4837.953
6115	e2	9	UNLOADING	4837.953	4847.965
6116	e2	9	TRANSPORTING	4847.965	4858.759
6117	e2	9	SETUP	4858.759	4864.168
6118	e2	9	LOADING	4864.168	4874.916
6119	e2	9	BUSY	4874.916	4885.296
6120	e2	9	UNLOADING	4885.296	4895.403
6121	e2	9	TRANSPORTING	4895.403	4906.17
6122	e2	9	SETUP	4906.17	4917.115
6123	e2	9	LOADING	4917.115	4927.142
6124	e2	9	BUSY	4927.142	4986.25
6125	e2	9	UNLOADING	4986.25	4996.887
6126	e2	9	TRANSPORTING	4996.887	5007.825
6127	e2	9	SETUP	5007.825	5020.977
6128	e2	9	LOADING	5020.977	5031.796
6129	e2	9	BUSY	5031.796	5042.01
6130	e2	9	UNLOADING	5042.01	5052.844
6131	e2	9	TRANSPORTING	5052.844	5063.1
6132	e2	9	SETUP	5063.1	5076.251
6133	e2	9	LOADING	5076.251	5086.968
6134	e2	9	BUSY	5086.968	5097.77
6135	e2	9	UNLOADING	5097.77	5108.231
6136	e2	9	TRANSPORTING	5108.231	5118.351
6137	e2	9	SETUP	5118.351	5131.502
6138	e2	9	LOADING	5131.502	5142.245
6139	e2	9	BUSY	5142.245	5152.302
6140	e2	9	UNLOADING	5152.302	5162.862
6141	e2	9	TRANSPORTING	5162.862	5173.23
6142	e2	9	SETUP	5173.23	5184.11
6143	e2	9	LOADING	5184.11	5194.17
6144	e2	9	BUSY	5194.17	5249.565
6145	e2	9	UNLOADING	5249.565	5259.794
6146	e2	9	TRANSPORTING	5259.794	5270.017
6147	e2	9	SETUP	5270.017	5280.897
6148	e2	9	LOADING	5280.897	5291.19
6149	e2	9	BUSY	5291.19	5351.06
6150	e2	9	UNLOADING	5351.06	5361.605
6151	e2	9	TRANSPORTING	5361.605	5372.306
6152	e2	9	SETUP	5372.306	5377.48
6153	e2	9	LOADING	5377.48	5387.52
6154	e2	9	BUSY	5387.52	5443.891
6155	e2	9	UNLOADING	5443.891	5454.688
6156	e2	9	TRANSPORTING	5454.688	5465.396
6157	e2	9	SETUP	5465.396	5478.36
6158	e2	9	LOADING	5478.36	5488.442
6159	e2	9	BUSY	5488.442	5498.921
6160	e2	9	UNLOADING	5498.921	5509.882
6161	e2	9	TRANSPORTING	5509.882	5520.121
6162	e2	9	SETUP	5520.121	5533.084
6163	e2	9	LOADING	5533.084	5543.566
6164	e2	9	BUSY	5543.566	5553.631
6165	e2	9	UNLOADING	5553.631	5563.74
6166	e2	9	TRANSPORTING	5563.74	5574.633
6167	e2	9	SETUP	5574.633	5580.033
6168	e2	9	LOADING	5580.033	5590.383
6169	e2	9	BUSY	5590.383	5600.513
6170	e2	9	UNLOADING	5600.513	5611.405
6171	e2	9	TRANSPORTING	5611.405	5621.837
6172	e2	9	SETUP	5621.837	5634.64
6173	e2	9	LOADING	5634.64	5645.158
6174	e2	9	BUSY	5645.158	5703.207
6175	e2	9	UNLOADING	5703.207	5714.124
6176	e2	9	TRANSPORTING	5714.124	5724.504
6177	e2	9	SETUP	5724.504	5737.308
6178	e2	9	LOADING	5737.308	5747.441
6179	e2	9	BUSY	5747.441	5805.072
6180	e2	9	UNLOADING	5805.072	5815.947
6181	e2	9	TRANSPORTING	5815.947	5826.36
6182	e2	9	SETUP	5826.36	5831.676
6183	e2	9	LOADING	5831.676	5841.837
6184	e2	9	BUSY	5841.837	5898.192
6185	e2	9	UNLOADING	5898.192	5909.044
6186	e2	9	TRANSPORTING	5909.044	5919.093
6187	e2	9	SETUP	5919.093	5931.126
6188	e2	9	LOADING	5931.126	5941.738
6189	e2	9	BUSY	5941.738	5952.028
6190	e2	9	UNLOADING	5952.028	5962.11
6191	e2	9	TRANSPORTING	5962.11	5972.881
6192	e2	9	SETUP	5972.881	5984.914
6193	e2	9	LOADING	5984.914	5995.517
6194	e2	9	BUSY	5995.517	6005.884
6195	e2	9	UNLOADING	6005.884	6016.516
6196	e2	9	TRANSPORTING	6016.516	6027.401
6197	e2	9	SETUP	6027.401	6032.722
6198	e2	9	LOADING	6032.722	6042.79
6199	e2	9	BUSY	6042.79	6053.393
6200	e2	9	UNLOADING	6053.393	6063.945
6201	e2	9	TRANSPORTING	6063.945	6074.476
6202	e2	9	SETUP	6074.476	6087.608
6203	e2	9	LOADING	6087.608	6098.543
6204	e2	9	BUSY	6098.543	6154.496
6205	e2	9	UNLOADING	6154.496	6164.662
6206	e2	9	TRANSPORTING	6164.662	6175.584
6207	e2	9	SETUP	6175.584	6188.716
6208	e2	9	LOADING	6188.716	6199.453
6209	e2	9	BUSY	6199.453	6258.958
6210	e2	9	UNLOADING	6258.958	6269.54
6211	e2	9	TRANSPORTING	6269.54	6279.987
6212	e2	9	SETUP	6279.987	6293.12
6213	e2	9	LOADING	6293.12	6303.585
6214	e2	9	BUSY	6303.585	6362.264
6215	e2	9	UNLOADING	6362.264	6372.576
6216	e2	9	TRANSPORTING	6372.576	6383.465
6217	e2	9	SETUP	6383.465	6394.186
6218	e2	9	LOADING	6394.186	6404.707
6219	e2	9	BUSY	6404.707	6415.675
6220	e2	9	UNLOADING	6415.675	6426.423
6221	e2	9	TRANSPORTING	6426.423	6437.164
6222	e2	9	SETUP	6437.164	6447.885
6223	e2	9	LOADING	6447.885	6458.418
6224	e2	9	BUSY	6458.418	6468.686
6225	e2	9	UNLOADING	6468.686	6479.433
6226	e2	9	TRANSPORTING	6479.433	6490.126
6227	e2	9	SETUP	6490.126	6495.386
6228	e2	9	LOADING	6495.386	6506.197
6229	e2	9	BUSY	6506.197	6516.727
6230	e2	9	UNLOADING	6516.727	6527.448
6231	e2	9	TRANSPORTING	6527.448	6537.977
6232	e2	9	IDLE	6537.977	6781.71
6233	e2	9	SETUP	6781.71	6787.066
6234	e2	9	LOADING	6787.066	6797.423
6235	e2	9	BUSY	6797.423	6808.354
6236	e2	9	UNLOADING	6808.354	6818.616
6237	e2	9	TRANSPORTING	6818.616	6829.01
6238	e2	9	SETUP	6829.01	6834.366
6239	e2	9	LOADING	6834.366	6844.683
6240	e2	9	BUSY	6844.683	6855.175
6241	e2	9	UNLOADING	6855.175	6866.145
6242	e2	9	TRANSPORTING	6866.145	6876.822
6243	e2	9	SETUP	6876.822	6882.177
6244	e2	9	LOADING	6882.177	6892.277
6245	e2	9	BUSY	6892.277	6902.697
6246	e2	9	UNLOADING	6902.697	6913.573
6247	e2	9	TRANSPORTING	6913.573	6924.349
6248	a1	10	LOADING	0	21.462
6249	a1	10	BUSY	21.462	255.689
6250	a1	10	UNLOADING	255.689	299.448
6251	a1	10	TRANSPORTING	299.448	301.507
6252	a1	10	IDLE	301.507	630.928
6253	a1	10	LOADING	630.928	651.242
6254	a1	10	BUSY	651.242	909.806
6255	a1	10	UNLOADING	909.806	952.782
6256	a1	10	TRANSPORTING	952.782	954.823
6257	a1	10	IDLE	954.823	2488.432
6258	b1	10	IDLE	0	16
6259	b1	10	LOADING	16	37.462
6260	b1	10	BUSY	37.462	271.689
6261	b1	10	UNLOADING	271.689	315.448
6262	b1	10	TRANSPORTING	315.448	317.507
6263	b1	10	IDLE	317.507	630.928
6264	b1	10	LOADING	630.928	651.242
6265	b1	10	BUSY	651.242	909.806
6266	b1	10	UNLOADING	909.806	952.782
6267	b1	10	TRANSPORTING	952.782	954.823
6268	b1	10	IDLE	954.823	2488.432
6269	c1	10	IDLE	0	301.507
6270	c1	10	LOADING	301.507	317.603
6271	c1	10	BUSY	317.603	348.833
6272	c1	10	UNLOADING	348.833	364.145
6273	c1	10	TRANSPORTING	364.145	366.212
6274	c1	10	IDLE	366.212	466.715
6275	c1	10	LOADING	466.715	483.167
6276	c1	10	BUSY	483.167	513.185
6277	c1	10	UNLOADING	513.185	529.631
6278	c1	10	TRANSPORTING	529.631	531.819
6279	c1	10	IDLE	531.819	564.031
6280	c1	10	LOADING	564.031	580.452
6281	c1	10	BUSY	580.452	613.263
6282	c1	10	UNLOADING	613.263	628.859
6283	c1	10	TRANSPORTING	628.859	630.928
6284	c1	10	IDLE	630.928	2488.432
6285	d1	10	IDLE	0	317.507
6286	d1	10	LOADING	317.507	333.603
6287	d1	10	BUSY	333.603	364.833
6288	d1	10	UNLOADING	364.833	380.145
6289	d1	10	TRANSPORTING	380.145	382.212
6290	d1	10	IDLE	382.212	2488.432
6291	e1	10	IDLE	0	366.212
6292	e1	10	SETUP	366.212	378.704
6293	e1	10	LOADING	378.704	388.911
6294	e1	10	BUSY	388.911	445.741
6295	e1	10	UNLOADING	445.741	456.709
6296	e1	10	TRANSPORTING	456.709	466.715
6297	e1	10	LOADING	466.715	477.679
6298	e1	10	BUSY	477.679	537.848
6299	e1	10	UNLOADING	537.848	548.795
6300	e1	10	TRANSPORTING	548.795	559.732
6301	e1	10	IDLE	559.732	954.823
6302	e1	10	SETUP	954.823	967.24
6303	e1	10	LOADING	967.24	977.534
6304	e1	10	BUSY	977.534	988.04
6305	e1	10	UNLOADING	988.04	998.156
6306	e1	10	TRANSPORTING	998.156	1008.927
6307	e1	10	SETUP	1008.927	1014.005
6308	e1	10	LOADING	1014.005	1024.383
6309	e1	10	BUSY	1024.383	1034.523
6310	e1	10	UNLOADING	1034.523	1045.218
6311	e1	10	TRANSPORTING	1045.218	1056.023
6312	e1	10	IDLE	1056.023	2488.432
6313	f1	10	IDLE	0	366.212
6314	f1	10	SETUP	366.212	378.704
6315	f1	10	LOADING	378.704	388.911
6316	f1	10	BUSY	388.911	445.741
6317	f1	10	UNLOADING	445.741	456.709
6318	f1	10	TRANSPORTING	456.709	466.715
6319	f1	10	SETUP	466.715	472.185
6320	f1	10	LOADING	472.185	483.132
6321	f1	10	BUSY	483.132	543.286
6322	f1	10	UNLOADING	543.286	553.683
6323	f1	10	TRANSPORTING	553.683	564.031
6324	f1	10	IDLE	564.031	954.823
6325	f1	10	SETUP	954.823	967.43
6326	f1	10	LOADING	967.43	977.546
6327	f1	10	BUSY	977.546	988.317
6328	f1	10	UNLOADING	988.317	998.977
6329	f1	10	TRANSPORTING	998.977	1009.134
6330	f1	10	SETUP	1009.134	1014.203
6331	f1	10	LOADING	1014.203	1024.898
6332	f1	10	BUSY	1024.898	1035.704
6333	f1	10	UNLOADING	1035.704	1045.709
6334	f1	10	TRANSPORTING	1045.709	1056.232
6335	f1	10	IDLE	1056.232	2488.432
6336	g1	10	IDLE	0	366.212
6337	g1	10	SETUP	366.212	378.704
6338	g1	10	LOADING	378.704	388.911
6339	g1	10	BUSY	388.911	445.741
6340	g1	10	UNLOADING	445.741	456.709
6341	g1	10	TRANSPORTING	456.709	466.715
6342	g1	10	SETUP	466.715	472.185
6343	g1	10	LOADING	472.185	483.132
6344	g1	10	BUSY	483.132	543.286
6345	g1	10	UNLOADING	543.286	553.683
6346	g1	10	TRANSPORTING	553.683	564.031
6347	g1	10	IDLE	564.031	954.823
6348	g1	10	SETUP	954.823	967.43
6349	g1	10	LOADING	967.43	977.546
6350	g1	10	BUSY	977.546	988.317
6351	g1	10	UNLOADING	988.317	998.977
6352	g1	10	TRANSPORTING	998.977	1009.134
6353	g1	10	SETUP	1009.134	1014.203
6354	g1	10	LOADING	1014.203	1024.898
6355	g1	10	BUSY	1024.898	1035.704
6356	g1	10	UNLOADING	1035.704	1045.709
6357	g1	10	TRANSPORTING	1045.709	1056.232
6358	g1	10	IDLE	1056.232	2488.432
6359	a2	10	IDLE	0	1009.134
6360	a2	10	LOADING	1009.134	1030.595
6361	a2	10	BUSY	1030.595	1264.822
6362	a2	10	UNLOADING	1264.822	1308.582
6363	a2	10	TRANSPORTING	1308.582	1310.64
6364	a2	10	IDLE	1310.64	1738.65
6365	a2	10	LOADING	1738.65	1758.963
6366	a2	10	BUSY	1758.963	2017.527
6367	a2	10	UNLOADING	2017.527	2060.503
6368	a2	10	TRANSPORTING	2060.503	2062.544
6369	a2	10	IDLE	2062.544	2488.432
6370	b2	10	IDLE	0	1056.232
6371	b2	10	LOADING	1056.232	1077.693
6372	b2	10	BUSY	1077.693	1311.92
6373	b2	10	UNLOADING	1311.92	1355.68
6374	b2	10	TRANSPORTING	1355.68	1357.739
6375	b2	10	IDLE	1357.739	2022.163
6376	b2	10	LOADING	2022.163	2042.477
6377	b2	10	BUSY	2042.477	2301.041
6378	b2	10	UNLOADING	2301.041	2344.017
6379	b2	10	TRANSPORTING	2344.017	2346.058
6380	b2	10	IDLE	2346.058	2488.432
6381	c2	10	IDLE	0	1310.64
6382	c2	10	LOADING	1310.64	1326.737
6383	c2	10	BUSY	1326.737	1357.967
6384	c2	10	UNLOADING	1357.967	1373.278
6385	c2	10	TRANSPORTING	1373.278	1375.345
6386	c2	10	IDLE	1375.345	1673.546
6387	c2	10	LOADING	1673.546	1689.998
6388	c2	10	BUSY	1689.998	1720.016
6389	c2	10	UNLOADING	1720.016	1736.462
6390	c2	10	TRANSPORTING	1736.462	1738.65
6391	c2	10	IDLE	1738.65	1955.266
6392	c2	10	LOADING	1955.266	1971.687
6393	c2	10	BUSY	1971.687	2004.498
6394	c2	10	UNLOADING	2004.498	2020.094
6395	c2	10	TRANSPORTING	2020.094	2022.163
6396	c2	10	IDLE	2022.163	2488.432
6397	d2	10	IDLE	0	1357.739
6398	d2	10	LOADING	1357.739	1373.835
6399	d2	10	BUSY	1373.835	1405.065
6400	d2	10	UNLOADING	1405.065	1420.377
6401	d2	10	TRANSPORTING	1420.377	1422.443
6402	d2	10	IDLE	1422.443	2488.432
6403	e2	10	IDLE	0	1375.345
6404	e2	10	SETUP	1375.345	1387.837
6405	e2	10	LOADING	1387.837	1398.045
6406	e2	10	BUSY	1398.045	1454.875
6407	e2	10	UNLOADING	1454.875	1465.843
6408	e2	10	TRANSPORTING	1465.843	1475.849
6409	e2	10	SETUP	1475.849	1488.341
6410	e2	10	LOADING	1488.341	1499.281
6411	e2	10	BUSY	1499.281	1559.49
6412	e2	10	UNLOADING	1559.49	1570.427
6413	e2	10	TRANSPORTING	1570.427	1580.824
6414	e2	10	SETUP	1580.824	1585.971
6415	e2	10	LOADING	1585.971	1596.478
6416	e2	10	BUSY	1596.478	1652.116
6417	e2	10	UNLOADING	1652.116	1662.886
6418	e2	10	TRANSPORTING	1662.886	1673.546
6419	e2	10	SETUP	1673.546	1678.735
6420	e2	10	LOADING	1678.735	1688.875
6421	e2	10	BUSY	1688.875	1747.697
6422	e2	10	UNLOADING	1747.697	1758.503
6423	e2	10	TRANSPORTING	1758.503	1768.508
6424	e2	10	SETUP	1768.508	1773.697
6425	e2	10	LOADING	1773.697	1784.441
6426	e2	10	BUSY	1784.441	1840.222
6427	e2	10	UNLOADING	1840.222	1850.703
6428	e2	10	TRANSPORTING	1850.703	1861.248
6429	e2	10	SETUP	1861.248	1866.437
6430	e2	10	LOADING	1866.437	1876.642
6431	e2	10	BUSY	1876.642	1935.071
6432	e2	10	UNLOADING	1935.071	1945.255
6433	e2	10	TRANSPORTING	1945.255	1955.266
6434	e2	10	IDLE	1955.266	2062.544
6435	e2	10	SETUP	2062.544	2074.758
6436	e2	10	LOADING	2074.758	2085.298
6437	e2	10	BUSY	2085.298	2096.272
6438	e2	10	UNLOADING	2096.272	2106.517
6439	e2	10	TRANSPORTING	2106.517	2116.912
6440	e2	10	SETUP	2116.912	2129.126
6441	e2	10	LOADING	2129.126	2139.558
6442	e2	10	BUSY	2139.558	2149.791
6443	e2	10	UNLOADING	2149.791	2160.681
6444	e2	10	TRANSPORTING	2160.681	2170.719
6445	e2	10	SETUP	2170.719	2176.047
6446	e2	10	LOADING	2176.047	2186.166
6447	e2	10	BUSY	2186.166	2196.819
6448	e2	10	UNLOADING	2196.819	2207.803
6449	e2	10	TRANSPORTING	2207.803	2218.01
6450	e2	10	IDLE	2218.01	2346.058
6451	e2	10	SETUP	2346.058	2351.289
6452	e2	10	LOADING	2351.289	2361.623
6453	e2	10	BUSY	2361.623	2372.066
6454	e2	10	UNLOADING	2372.066	2382.57
6455	e2	10	TRANSPORTING	2382.57	2393.569
6456	e2	10	SETUP	2393.569	2398.801
6457	e2	10	LOADING	2398.801	2409.71
6458	e2	10	BUSY	2409.71	2420.218
6459	e2	10	UNLOADING	2420.218	2430.71
6460	e2	10	TRANSPORTING	2430.71	2441.138
6461	e2	10	SETUP	2441.138	2446.37
6462	e2	10	LOADING	2446.37	2457.087
6463	e2	10	BUSY	2457.087	2468.05
6464	e2	10	UNLOADING	2468.05	2478.259
6465	e2	10	TRANSPORTING	2478.259	2488.432
6466	a1	11	IDLE	0	8
6467	a1	11	LOADING	8	29.462
6468	a1	11	BUSY	29.462	263.689
6469	a1	11	UNLOADING	263.689	307.448
6470	a1	11	TRANSPORTING	307.448	309.507
6471	a1	11	IDLE	309.507	638.928
6472	a1	11	LOADING	638.928	659.242
6473	a1	11	BUSY	659.242	917.806
6474	a1	11	UNLOADING	917.806	960.782
6475	a1	11	TRANSPORTING	960.782	962.823
6476	a1	11	IDLE	962.823	2504.096
6477	b1	11	IDLE	0	24
6478	b1	11	LOADING	24	45.462
6479	b1	11	BUSY	45.462	279.689
6480	b1	11	UNLOADING	279.689	323.448
6481	b1	11	TRANSPORTING	323.448	325.507
6482	b1	11	IDLE	325.507	638.928
6483	b1	11	LOADING	638.928	659.242
6484	b1	11	BUSY	659.242	917.806
6485	b1	11	UNLOADING	917.806	960.782
6486	b1	11	TRANSPORTING	960.782	962.823
6487	b1	11	IDLE	962.823	2504.096
6488	c1	11	IDLE	0	309.507
6489	c1	11	LOADING	309.507	325.603
6490	c1	11	BUSY	325.603	356.833
6491	c1	11	UNLOADING	356.833	372.145
6492	c1	11	TRANSPORTING	372.145	374.212
6493	c1	11	IDLE	374.212	474.715
6494	c1	11	LOADING	474.715	491.167
6495	c1	11	BUSY	491.167	521.185
6496	c1	11	UNLOADING	521.185	537.631
6497	c1	11	TRANSPORTING	537.631	539.819
6498	c1	11	IDLE	539.819	572.031
6499	c1	11	LOADING	572.031	588.452
6500	c1	11	BUSY	588.452	621.263
6501	c1	11	UNLOADING	621.263	636.859
6502	c1	11	TRANSPORTING	636.859	638.928
6503	c1	11	IDLE	638.928	2504.096
6504	d1	11	IDLE	0	325.507
6505	d1	11	LOADING	325.507	341.603
6506	d1	11	BUSY	341.603	372.833
6507	d1	11	UNLOADING	372.833	388.145
6508	d1	11	TRANSPORTING	388.145	390.212
6509	d1	11	IDLE	390.212	2504.096
6510	e1	11	IDLE	0	374.212
6511	e1	11	SETUP	374.212	386.704
6512	e1	11	LOADING	386.704	396.911
6513	e1	11	BUSY	396.911	453.741
6514	e1	11	UNLOADING	453.741	464.709
6515	e1	11	TRANSPORTING	464.709	474.715
6516	e1	11	LOADING	474.715	485.679
6517	e1	11	BUSY	485.679	545.848
6518	e1	11	UNLOADING	545.848	556.795
6519	e1	11	TRANSPORTING	556.795	567.732
6520	e1	11	IDLE	567.732	962.823
6521	e1	11	SETUP	962.823	975.24
6522	e1	11	LOADING	975.24	985.534
6523	e1	11	BUSY	985.534	996.04
6524	e1	11	UNLOADING	996.04	1006.156
6525	e1	11	TRANSPORTING	1006.156	1016.927
6526	e1	11	SETUP	1016.927	1022.005
6527	e1	11	LOADING	1022.005	1032.383
6528	e1	11	BUSY	1032.383	1042.523
6529	e1	11	UNLOADING	1042.523	1053.218
6530	e1	11	TRANSPORTING	1053.218	1064.023
6531	e1	11	IDLE	1064.023	2504.096
6532	f1	11	IDLE	0	374.212
6533	f1	11	SETUP	374.212	386.704
6534	f1	11	LOADING	386.704	396.911
6535	f1	11	BUSY	396.911	453.741
6536	f1	11	UNLOADING	453.741	464.709
6537	f1	11	TRANSPORTING	464.709	474.715
6538	f1	11	LOADING	474.715	485.679
6539	f1	11	BUSY	485.679	545.848
6540	f1	11	UNLOADING	545.848	556.795
6541	f1	11	TRANSPORTING	556.795	567.732
6542	f1	11	IDLE	567.732	962.823
6543	f1	11	SETUP	962.823	973.17
6544	f1	11	LOADING	973.17	983.464
6545	f1	11	BUSY	983.464	993.971
6546	f1	11	UNLOADING	993.971	1004.087
6547	f1	11	TRANSPORTING	1004.087	1014.857
6548	f1	11	SETUP	1014.857	1019.936
6549	f1	11	LOADING	1019.936	1030.314
6550	f1	11	BUSY	1030.314	1040.453
6551	f1	11	UNLOADING	1040.453	1051.148
6552	f1	11	TRANSPORTING	1051.148	1061.954
6553	f1	11	IDLE	1061.954	2504.096
6554	g1	11	IDLE	0	374.212
6555	g1	11	SETUP	374.212	386.704
6556	g1	11	LOADING	386.704	396.911
6557	g1	11	BUSY	396.911	453.741
6558	g1	11	UNLOADING	453.741	464.709
6559	g1	11	TRANSPORTING	464.709	474.715
6560	g1	11	SETUP	474.715	480.185
6561	g1	11	LOADING	480.185	491.132
6562	g1	11	BUSY	491.132	551.286
6563	g1	11	UNLOADING	551.286	561.683
6564	g1	11	TRANSPORTING	561.683	572.031
6565	g1	11	IDLE	572.031	962.823
6566	g1	11	SETUP	962.823	975.43
6567	g1	11	LOADING	975.43	985.546
6568	g1	11	BUSY	985.546	996.317
6569	g1	11	UNLOADING	996.317	1006.977
6570	g1	11	TRANSPORTING	1006.977	1017.134
6571	g1	11	SETUP	1017.134	1022.203
6572	g1	11	LOADING	1022.203	1032.898
6573	g1	11	BUSY	1032.898	1043.704
6574	g1	11	UNLOADING	1043.704	1053.709
6575	g1	11	TRANSPORTING	1053.709	1064.232
6576	g1	11	IDLE	1064.232	2504.096
6577	a2	11	IDLE	0	1017.134
6578	a2	11	LOADING	1017.134	1038.595
6579	a2	11	BUSY	1038.595	1272.822
6580	a2	11	UNLOADING	1272.822	1316.582
6581	a2	11	TRANSPORTING	1316.582	1318.64
6582	a2	11	IDLE	1318.64	1755.386
6583	a2	11	LOADING	1755.386	1775.7
6584	a2	11	BUSY	1775.7	2034.264
6585	a2	11	UNLOADING	2034.264	2077.24
6586	a2	11	TRANSPORTING	2077.24	2079.281
6587	a2	11	IDLE	2079.281	2504.096
6588	b2	11	IDLE	0	1064.232
6589	b2	11	LOADING	1064.232	1085.693
6590	b2	11	BUSY	1085.693	1319.92
6591	b2	11	UNLOADING	1319.92	1363.68
6592	b2	11	TRANSPORTING	1363.68	1365.739
6593	b2	11	IDLE	1365.739	2037.813
6594	b2	11	LOADING	2037.813	2058.127
6595	b2	11	BUSY	2058.127	2316.691
6596	b2	11	UNLOADING	2316.691	2359.667
6597	b2	11	TRANSPORTING	2359.667	2361.708
6598	b2	11	IDLE	2361.708	2504.096
6599	c2	11	IDLE	0	1318.64
6600	c2	11	LOADING	1318.64	1334.737
6601	c2	11	BUSY	1334.737	1365.967
6602	c2	11	UNLOADING	1365.967	1381.278
6603	c2	11	TRANSPORTING	1381.278	1383.345
6604	c2	11	IDLE	1383.345	1690.283
6605	c2	11	LOADING	1690.283	1706.734
6606	c2	11	BUSY	1706.734	1736.753
6607	c2	11	UNLOADING	1736.753	1753.198
6608	c2	11	TRANSPORTING	1753.198	1755.386
6609	c2	11	IDLE	1755.386	1970.916
6610	c2	11	LOADING	1970.916	1987.337
6611	c2	11	BUSY	1987.337	2020.148
6612	c2	11	UNLOADING	2020.148	2035.744
6613	c2	11	TRANSPORTING	2035.744	2037.813
6614	c2	11	IDLE	2037.813	2504.096
6615	d2	11	IDLE	0	1365.739
6616	d2	11	LOADING	1365.739	1381.835
6617	d2	11	BUSY	1381.835	1413.065
6618	d2	11	UNLOADING	1413.065	1428.377
6619	d2	11	TRANSPORTING	1428.377	1430.443
6620	d2	11	IDLE	1430.443	2504.096
6621	e2	11	IDLE	0	1383.345
6622	e2	11	SETUP	1383.345	1395.837
6623	e2	11	LOADING	1395.837	1406.045
6624	e2	11	BUSY	1406.045	1462.875
6625	e2	11	UNLOADING	1462.875	1473.843
6626	e2	11	TRANSPORTING	1473.843	1483.849
6627	e2	11	SETUP	1483.849	1496.341
6628	e2	11	LOADING	1496.341	1507.281
6629	e2	11	BUSY	1507.281	1567.49
6630	e2	11	UNLOADING	1567.49	1578.427
6631	e2	11	TRANSPORTING	1578.427	1588.824
6632	e2	11	SETUP	1588.824	1601.317
6633	e2	11	LOADING	1601.317	1611.611
6634	e2	11	BUSY	1611.611	1669.396
6635	e2	11	UNLOADING	1669.396	1679.512
6636	e2	11	TRANSPORTING	1679.512	1690.283
6637	e2	11	SETUP	1690.283	1695.361
6638	e2	11	LOADING	1695.361	1705.739
6639	e2	11	BUSY	1705.739	1761.508
6640	e2	11	UNLOADING	1761.508	1772.203
6641	e2	11	TRANSPORTING	1772.203	1783.008
6642	e2	11	SETUP	1783.008	1788.087
6643	e2	11	LOADING	1788.087	1798.61
6644	e2	11	BUSY	1798.61	1857.702
6645	e2	11	UNLOADING	1857.702	1867.844
6646	e2	11	TRANSPORTING	1867.844	1878.325
6647	e2	11	SETUP	1878.325	1883.404
6648	e2	11	LOADING	1883.404	1893.981
6649	e2	11	BUSY	1893.981	1950.108
6650	e2	11	UNLOADING	1950.108	1960.731
6651	e2	11	TRANSPORTING	1960.731	1970.916
6652	e2	11	IDLE	1970.916	2079.281
6653	e2	11	SETUP	2079.281	2091.474
6654	e2	11	LOADING	2091.474	2101.652
6655	e2	11	BUSY	2101.652	2112.192
6656	e2	11	UNLOADING	2112.192	2123.166
6657	e2	11	TRANSPORTING	2123.166	2133.412
6658	e2	11	SETUP	2133.412	2145.605
6659	e2	11	LOADING	2145.605	2155.822
6660	e2	11	BUSY	2155.822	2166.254
6661	e2	11	UNLOADING	2166.254	2176.488
6662	e2	11	TRANSPORTING	2176.488	2187.378
6663	e2	11	SETUP	2187.378	2199.571
6664	e2	11	LOADING	2199.571	2210.163
6665	e2	11	BUSY	2210.163	2220.818
6666	e2	11	UNLOADING	2220.818	2230.938
6667	e2	11	TRANSPORTING	2230.938	2241.591
6668	e2	11	IDLE	2241.591	2361.708
6669	e2	11	SETUP	2361.708	2366.811
6670	e2	11	LOADING	2366.811	2377.186
6671	e2	11	BUSY	2377.186	2387.649
6672	e2	11	UNLOADING	2387.649	2397.983
6673	e2	11	TRANSPORTING	2397.983	2408.426
6674	e2	11	SETUP	2408.426	2413.529
6675	e2	11	LOADING	2413.529	2424.528
6676	e2	11	BUSY	2424.528	2435.159
6677	e2	11	UNLOADING	2435.159	2446.068
6678	e2	11	TRANSPORTING	2446.068	2456.576
6679	e2	11	SETUP	2456.576	2461.679
6680	e2	11	LOADING	2461.679	2472.108
6681	e2	11	BUSY	2472.108	2482.416
6682	e2	11	UNLOADING	2482.416	2493.133
6683	e2	11	TRANSPORTING	2493.133	2504.096
6684	a1	12	IDLE	0	16
6685	a1	12	LOADING	16	37.462
6686	a1	12	BUSY	37.462	271.689
6687	a1	12	UNLOADING	271.689	315.448
6688	a1	12	TRANSPORTING	315.448	317.507
6689	a1	12	LOADING	317.507	337.82
6690	a1	12	BUSY	337.82	571.33
6691	a1	12	UNLOADING	571.33	614.306
6692	a1	12	TRANSPORTING	614.306	616.347
6693	a1	12	LOADING	616.347	636.703
6694	a1	12	BUSY	636.703	916.536
6695	a1	12	UNLOADING	916.536	957.468
6696	a1	12	TRANSPORTING	957.468	959.492
6697	a1	12	LOADING	959.492	980.419
6698	a1	12	BUSY	980.419	1246.721
6699	a1	12	UNLOADING	1246.721	1288.752
6700	a1	12	TRANSPORTING	1288.752	1290.944
6701	a1	12	LOADING	1290.944	1312.12
6702	a1	12	BUSY	1312.12	1584.944
6703	a1	12	UNLOADING	1584.944	1628.877
6704	a1	12	TRANSPORTING	1628.877	1630.878
6705	a1	12	LOADING	1630.878	1652.325
6706	a1	12	BUSY	1652.325	1888.789
6707	a1	12	UNLOADING	1888.789	1931.257
6708	a1	12	TRANSPORTING	1931.257	1933.375
6709	a1	12	LOADING	1933.375	1954.583
6710	a1	12	BUSY	1954.583	2198.7
6711	a1	12	UNLOADING	2198.7	2240.393
6712	a1	12	TRANSPORTING	2240.393	2242.401
6713	a1	12	LOADING	2242.401	2263.929
6714	a1	12	BUSY	2263.929	2544.408
6715	a1	12	UNLOADING	2544.408	2588.037
6716	a1	12	TRANSPORTING	2588.037	2590.159
6717	a1	12	LOADING	2590.159	2611.087
6718	a1	12	BUSY	2611.087	2883.328
6719	a1	12	UNLOADING	2883.328	2925.904
6720	a1	12	TRANSPORTING	2925.904	2928.03
6721	a1	12	LOADING	2928.03	2948.114
6722	a1	12	BUSY	2948.114	3181.633
6723	a1	12	UNLOADING	3181.633	3222.9
6724	a1	12	TRANSPORTING	3222.9	3224.973
6725	a1	12	IDLE	3224.973	3440.195
6726	a1	12	LOADING	3440.195	3460.457
6727	a1	12	BUSY	3460.457	3726.791
6728	a1	12	UNLOADING	3726.791	3769.916
6729	a1	12	TRANSPORTING	3769.916	3771.942
6730	a1	12	LOADING	3771.942	3792.443
6731	a1	12	BUSY	3792.443	4065.898
6732	a1	12	UNLOADING	4065.898	4109.217
6733	a1	12	TRANSPORTING	4109.217	4111.405
6734	a1	12	IDLE	4111.405	7117.527
6735	b1	12	IDLE	0	40
6736	b1	12	LOADING	40	61.462
6737	b1	12	BUSY	61.462	295.689
6738	b1	12	UNLOADING	295.689	339.448
6739	b1	12	TRANSPORTING	339.448	341.507
6740	b1	12	LOADING	341.507	361.82
6741	b1	12	BUSY	361.82	595.33
6742	b1	12	UNLOADING	595.33	638.306
6743	b1	12	TRANSPORTING	638.306	640.347
6744	b1	12	LOADING	640.347	660.703
6745	b1	12	BUSY	660.703	897.862
6746	b1	12	UNLOADING	897.862	938.794
6747	b1	12	TRANSPORTING	938.794	940.818
6748	b1	12	LOADING	940.818	961.745
6749	b1	12	BUSY	961.745	1228.047
6750	b1	12	UNLOADING	1228.047	1270.078
6751	b1	12	TRANSPORTING	1270.078	1272.27
6752	b1	12	LOADING	1272.27	1293.446
6753	b1	12	BUSY	1293.446	1566.27
6754	b1	12	UNLOADING	1566.27	1610.203
6755	b1	12	TRANSPORTING	1610.203	1612.205
6756	b1	12	LOADING	1612.205	1633.651
6757	b1	12	BUSY	1633.651	1870.115
6758	b1	12	UNLOADING	1870.115	1912.583
6759	b1	12	TRANSPORTING	1912.583	1914.701
6760	b1	12	LOADING	1914.701	1935.909
6761	b1	12	BUSY	1935.909	2180.026
6762	b1	12	UNLOADING	2180.026	2221.719
6763	b1	12	TRANSPORTING	2221.719	2223.728
6764	b1	12	LOADING	2223.728	2245.255
6765	b1	12	BUSY	2245.255	2525.734
6766	b1	12	UNLOADING	2525.734	2569.364
6767	b1	12	TRANSPORTING	2569.364	2571.485
6768	b1	12	LOADING	2571.485	2592.413
6769	b1	12	BUSY	2592.413	2864.654
6770	b1	12	UNLOADING	2864.654	2907.23
6771	b1	12	TRANSPORTING	2907.23	2909.356
6772	b1	12	LOADING	2909.356	2929.44
6773	b1	12	BUSY	2929.44	3162.959
6774	b1	12	UNLOADING	3162.959	3204.226
6775	b1	12	TRANSPORTING	3204.226	3206.299
6776	b1	12	LOADING	3206.299	3226.561
6777	b1	12	BUSY	3226.561	3452.277
6778	b1	12	UNLOADING	3452.277	3495.402
6779	b1	12	TRANSPORTING	3495.402	3497.428
6780	b1	12	IDLE	3497.428	3526.729
6781	b1	12	LOADING	3526.729	3547.229
6782	b1	12	BUSY	3547.229	3820.685
6783	b1	12	UNLOADING	3820.685	3864.004
6784	b1	12	TRANSPORTING	3864.004	3866.191
6785	b1	12	IDLE	3866.191	7117.527
6786	c1	12	IDLE	0	317.507
6787	c1	12	LOADING	317.507	333.603
6788	c1	12	BUSY	333.603	364.833
6789	c1	12	UNLOADING	364.833	380.145
6790	c1	12	TRANSPORTING	380.145	382.212
6791	c1	12	IDLE	382.212	482.715
6792	c1	12	LOADING	482.715	499.167
6793	c1	12	BUSY	499.167	529.185
6794	c1	12	UNLOADING	529.185	545.631
6795	c1	12	TRANSPORTING	545.631	547.819
6796	c1	12	IDLE	547.819	575.732
6797	c1	12	LOADING	575.732	592.153
6798	c1	12	BUSY	592.153	624.964
6799	c1	12	UNLOADING	624.964	640.56
6800	c1	12	TRANSPORTING	640.56	642.63
6801	c1	12	LOADING	642.63	658.071
6802	c1	12	BUSY	658.071	689.59
6803	c1	12	UNLOADING	689.59	704.764
6804	c1	12	TRANSPORTING	704.764	706.918
6805	c1	12	IDLE	706.918	769.559
6806	c1	12	LOADING	769.559	785.549
6807	c1	12	BUSY	785.549	816.019
6808	c1	12	UNLOADING	816.019	831.587
6809	c1	12	TRANSPORTING	831.587	833.615
6810	c1	12	IDLE	833.615	859.73
6811	c1	12	LOADING	859.73	875.772
6812	c1	12	BUSY	875.772	908.188
6813	c1	12	UNLOADING	908.188	923.196
6814	c1	12	TRANSPORTING	923.196	925.3
6815	c1	12	IDLE	925.3	940.818
6816	c1	12	LOADING	940.818	956.934
6817	c1	12	BUSY	956.934	987.36
6818	c1	12	UNLOADING	987.36	1003.083
6819	c1	12	TRANSPORTING	1003.083	1005.192
6820	c1	12	IDLE	1005.192	1111.061
6821	c1	12	LOADING	1111.061	1126.927
6822	c1	12	BUSY	1126.927	1157.542
6823	c1	12	UNLOADING	1157.542	1173.477
6824	c1	12	TRANSPORTING	1173.477	1175.514
6825	c1	12	IDLE	1175.514	1914.701
6826	c1	12	LOADING	1914.701	1929.717
6827	c1	12	BUSY	1929.717	1960.2
6828	c1	12	UNLOADING	1960.2	1975.467
6829	c1	12	TRANSPORTING	1975.467	1977.575
6830	c1	12	IDLE	1977.575	2076.482
6831	c1	12	LOADING	2076.482	2092.943
6832	c1	12	BUSY	2092.943	2123.679
6833	c1	12	UNLOADING	2123.679	2139.271
6834	c1	12	TRANSPORTING	2139.271	2141.314
6835	c1	12	IDLE	2141.314	2169.021
6836	c1	12	LOADING	2169.021	2184.669
6837	c1	12	BUSY	2184.669	2215.368
6838	c1	12	UNLOADING	2215.368	2231.703
6839	c1	12	TRANSPORTING	2231.703	2233.711
6840	c1	12	IDLE	2233.711	2242.401
6841	c1	12	LOADING	2242.401	2258.29
6842	c1	12	BUSY	2258.29	2290.256
6843	c1	12	UNLOADING	2290.256	2305.435
6844	c1	12	TRANSPORTING	2305.435	2307.566
6845	c1	12	IDLE	2307.566	2376.964
6846	c1	12	LOADING	2376.964	2393.44
6847	c1	12	BUSY	2393.44	2424.06
6848	c1	12	UNLOADING	2424.06	2439.622
6849	c1	12	TRANSPORTING	2439.622	2441.715
6850	c1	12	IDLE	2441.715	2468.356
6851	c1	12	LOADING	2468.356	2483.857
6852	c1	12	BUSY	2483.857	2515.187
6853	c1	12	UNLOADING	2515.187	2530.943
6854	c1	12	TRANSPORTING	2530.943	2533.143
6855	c1	12	IDLE	2533.143	3206.299
6856	c1	12	LOADING	3206.299	3222.245
6857	c1	12	BUSY	3222.245	3254.973
6858	c1	12	UNLOADING	3254.973	3270.735
6859	c1	12	TRANSPORTING	3270.735	3272.833
6860	c1	12	IDLE	3272.833	3375.359
6861	c1	12	LOADING	3375.359	3391.002
6862	c1	12	BUSY	3391.002	3421.926
6863	c1	12	UNLOADING	3421.926	3438.002
6864	c1	12	TRANSPORTING	3438.002	3440.195
6865	c1	12	IDLE	3440.195	3462.962
6866	c1	12	LOADING	3462.962	3478.276
6867	c1	12	BUSY	3478.276	3508.794
6868	c1	12	UNLOADING	3508.794	3524.617
6869	c1	12	TRANSPORTING	3524.617	3526.729
6870	c1	12	IDLE	3526.729	3652.112
6871	c1	12	LOADING	3652.112	3667.994
6872	c1	12	BUSY	3667.994	3700.361
6873	c1	12	UNLOADING	3700.361	3716.41
6874	c1	12	TRANSPORTING	3716.41	3718.451
6875	c1	12	IDLE	3718.451	7117.527
6876	d1	12	IDLE	0	341.507
6877	d1	12	LOADING	341.507	357.603
6878	d1	12	BUSY	357.603	388.833
6879	d1	12	UNLOADING	388.833	404.145
6880	d1	12	TRANSPORTING	404.145	406.212
6881	d1	12	IDLE	406.212	616.347
6882	d1	12	LOADING	616.347	632.798
6883	d1	12	BUSY	632.798	662.817
6884	d1	12	UNLOADING	662.817	679.262
6885	d1	12	TRANSPORTING	679.262	681.45
6886	d1	12	IDLE	681.45	1933.375
6887	d1	12	LOADING	1933.375	1949.796
6888	d1	12	BUSY	1949.796	1982.607
6889	d1	12	UNLOADING	1982.607	1998.203
6890	d1	12	TRANSPORTING	1998.203	2000.272
6891	d1	12	IDLE	2000.272	2223.728
6892	d1	12	LOADING	2223.728	2239.169
6893	d1	12	BUSY	2239.169	2270.688
6894	d1	12	UNLOADING	2270.688	2285.862
6895	d1	12	TRANSPORTING	2285.862	2288.016
6896	d1	12	IDLE	2288.016	3224.973
6897	d1	12	LOADING	3224.973	3240.963
6898	d1	12	BUSY	3240.963	3271.433
6899	d1	12	UNLOADING	3271.433	3287
6900	d1	12	TRANSPORTING	3287	3289.028
6901	d1	12	IDLE	3289.028	3497.428
6902	d1	12	LOADING	3497.428	3513.471
6903	d1	12	BUSY	3513.471	3545.886
6904	d1	12	UNLOADING	3545.886	3560.894
6905	d1	12	TRANSPORTING	3560.894	3562.998
6906	d1	12	IDLE	3562.998	7117.527
6907	e1	12	IDLE	0	382.212
6908	e1	12	SETUP	382.212	394.704
6909	e1	12	LOADING	394.704	404.911
6910	e1	12	BUSY	404.911	461.741
6911	e1	12	UNLOADING	461.741	472.709
6912	e1	12	TRANSPORTING	472.709	482.715
6913	e1	12	LOADING	482.715	493.679
6914	e1	12	BUSY	493.679	553.848
6915	e1	12	UNLOADING	553.848	564.795
6916	e1	12	TRANSPORTING	564.795	575.732
6917	e1	12	IDLE	575.732	681.45
6918	e1	12	LOADING	681.45	691.847
6919	e1	12	BUSY	691.847	748.759
6920	e1	12	UNLOADING	748.759	759.053
6921	e1	12	TRANSPORTING	759.053	769.559
6922	e1	12	LOADING	769.559	779.675
6923	e1	12	BUSY	779.675	838.913
6924	e1	12	UNLOADING	838.913	849.573
6925	e1	12	TRANSPORTING	849.573	859.73
6926	e1	12	IDLE	859.73	959.492
6927	e1	12	SETUP	959.492	969.632
6928	e1	12	LOADING	969.632	980.327
6929	e1	12	BUSY	980.327	991.132
6930	e1	12	UNLOADING	991.132	1001.137
6931	e1	12	TRANSPORTING	1001.137	1011.66
6932	e1	12	SETUP	1011.66	1021.802
6933	e1	12	LOADING	1021.802	1032.284
6934	e1	12	BUSY	1032.284	1090.279
6935	e1	12	UNLOADING	1090.279	1100.856
6936	e1	12	TRANSPORTING	1100.856	1111.061
6937	e1	12	IDLE	1111.061	1272.27
6938	e1	12	SETUP	1272.27	1282.455
6939	e1	12	LOADING	1282.455	1292.466
6940	e1	12	BUSY	1292.466	1302.627
6941	e1	12	UNLOADING	1302.627	1312.805
6942	e1	12	TRANSPORTING	1312.805	1323.345
6943	e1	12	LOADING	1323.345	1334.319
6944	e1	12	BUSY	1334.319	1344.564
6945	e1	12	UNLOADING	1344.564	1354.959
6946	e1	12	TRANSPORTING	1354.959	1365.176
6947	e1	12	IDLE	1365.176	1612.205
6948	e1	12	LOADING	1612.205	1622.637
6949	e1	12	BUSY	1622.637	1632.87
6950	e1	12	UNLOADING	1632.87	1643.76
6951	e1	12	TRANSPORTING	1643.76	1653.798
6952	e1	12	LOADING	1653.798	1664.39
6953	e1	12	BUSY	1664.39	1675.046
6954	e1	12	UNLOADING	1675.046	1685.165
6955	e1	12	TRANSPORTING	1685.165	1695.818
6956	e1	12	IDLE	1695.818	1977.575
6957	e1	12	SETUP	1977.575	1987.782
6958	e1	12	LOADING	1987.782	1998.157
6959	e1	12	BUSY	1998.157	2055.705
6960	e1	12	UNLOADING	2055.705	2066.039
6961	e1	12	TRANSPORTING	2066.039	2076.482
6962	e1	12	LOADING	2076.482	2086.986
6963	e1	12	BUSY	2086.986	2147.481
6964	e1	12	UNLOADING	2147.481	2158.111
6965	e1	12	TRANSPORTING	2158.111	2169.021
6966	e1	12	IDLE	2169.021	2288.016
6967	e1	12	LOADING	2288.016	2298.524
6968	e1	12	BUSY	2298.524	2356.227
6969	e1	12	UNLOADING	2356.227	2366.656
6970	e1	12	TRANSPORTING	2366.656	2376.964
6971	e1	12	LOADING	2376.964	2387.681
6972	e1	12	BUSY	2387.681	2447.974
6973	e1	12	UNLOADING	2447.974	2458.184
6974	e1	12	TRANSPORTING	2458.184	2468.356
6975	e1	12	IDLE	2468.356	2571.485
6976	e1	12	SETUP	2571.485	2582.041
6977	e1	12	LOADING	2582.041	2592.628
6978	e1	12	BUSY	2592.628	2603.418
6979	e1	12	UNLOADING	2603.418	2614.117
6980	e1	12	TRANSPORTING	2614.117	2624.321
6981	e1	12	LOADING	2624.321	2634.576
6982	e1	12	BUSY	2634.576	2645.354
6983	e1	12	UNLOADING	2645.354	2655.579
6984	e1	12	TRANSPORTING	2655.579	2666.562
6985	e1	12	IDLE	2666.562	2909.356
6986	e1	12	LOADING	2909.356	2920.16
6987	e1	12	BUSY	2920.16	2930.996
6988	e1	12	UNLOADING	2930.996	2941.159
6989	e1	12	TRANSPORTING	2941.159	2951.797
6990	e1	12	LOADING	2951.797	2961.805
6991	e1	12	BUSY	2961.805	2972.436
6992	e1	12	UNLOADING	2972.436	2982.644
6993	e1	12	TRANSPORTING	2982.644	2993.525
6994	e1	12	IDLE	2993.525	3272.833
6995	e1	12	SETUP	3272.833	3283.556
6996	e1	12	LOADING	3283.556	3294.066
6997	e1	12	BUSY	3294.066	3354.495
6998	e1	12	UNLOADING	3354.495	3364.648
6999	e1	12	TRANSPORTING	3364.648	3375.359
7000	e1	12	LOADING	3375.359	3386.183
7001	e1	12	BUSY	3386.183	3441.863
7002	e1	12	UNLOADING	3441.863	3452.48
7003	e1	12	TRANSPORTING	3452.48	3462.962
7004	e1	12	IDLE	3462.962	3562.998
7005	e1	12	LOADING	3562.998	3573.098
7006	e1	12	BUSY	3573.098	3631.492
7007	e1	12	UNLOADING	3631.492	3641.521
7008	e1	12	TRANSPORTING	3641.521	3652.112
7009	e1	12	IDLE	3652.112	3771.942
7010	e1	12	SETUP	3771.942	3782.016
7011	e1	12	LOADING	3782.016	3792.696
7012	e1	12	BUSY	3792.696	3802.976
7013	e1	12	UNLOADING	3802.976	3813.58
7014	e1	12	TRANSPORTING	3813.58	3824.43
7015	e1	12	IDLE	3824.43	3866.191
7016	e1	12	LOADING	3866.191	3876.545
7017	e1	12	BUSY	3876.545	3887.144
7018	e1	12	UNLOADING	3887.144	3897.436
7019	e1	12	TRANSPORTING	3897.436	3908.312
7020	e1	12	IDLE	3908.312	4111.405
7021	e1	12	LOADING	4111.405	4122.149
7022	e1	12	BUSY	4122.149	4132.572
7023	e1	12	UNLOADING	4132.572	4142.948
7024	e1	12	TRANSPORTING	4142.948	4153.219
7025	e1	12	IDLE	4153.219	7117.527
7026	f1	12	IDLE	0	382.212
7027	f1	12	SETUP	382.212	394.704
7028	f1	12	LOADING	394.704	404.911
7029	f1	12	BUSY	404.911	461.741
7030	f1	12	UNLOADING	461.741	472.709
7031	f1	12	TRANSPORTING	472.709	482.715
7032	f1	12	LOADING	482.715	493.679
7033	f1	12	BUSY	493.679	553.848
7034	f1	12	UNLOADING	553.848	564.795
7035	f1	12	TRANSPORTING	564.795	575.732
7036	f1	12	IDLE	575.732	681.45
7037	f1	12	LOADING	681.45	691.847
7038	f1	12	BUSY	691.847	748.759
7039	f1	12	UNLOADING	748.759	759.053
7040	f1	12	TRANSPORTING	759.053	769.559
7041	f1	12	LOADING	769.559	779.675
7042	f1	12	BUSY	779.675	838.913
7043	f1	12	UNLOADING	838.913	849.573
7044	f1	12	TRANSPORTING	849.573	859.73
7045	f1	12	IDLE	859.73	959.492
7046	f1	12	SETUP	959.492	969.632
7047	f1	12	LOADING	969.632	980.327
7048	f1	12	BUSY	980.327	991.132
7049	f1	12	UNLOADING	991.132	1001.137
7050	f1	12	TRANSPORTING	1001.137	1011.66
7051	f1	12	SETUP	1011.66	1021.802
7052	f1	12	LOADING	1021.802	1032.284
7053	f1	12	BUSY	1032.284	1090.279
7054	f1	12	UNLOADING	1090.279	1100.856
7055	f1	12	TRANSPORTING	1100.856	1111.061
7056	f1	12	IDLE	1111.061	1272.27
7057	f1	12	SETUP	1272.27	1282.455
7058	f1	12	LOADING	1282.455	1292.466
7059	f1	12	BUSY	1292.466	1302.627
7060	f1	12	UNLOADING	1302.627	1312.805
7061	f1	12	TRANSPORTING	1312.805	1323.345
7062	f1	12	LOADING	1323.345	1334.319
7063	f1	12	BUSY	1334.319	1344.564
7064	f1	12	UNLOADING	1344.564	1354.959
7065	f1	12	TRANSPORTING	1354.959	1365.176
7066	f1	12	IDLE	1365.176	1612.205
7067	f1	12	LOADING	1612.205	1622.637
7068	f1	12	BUSY	1622.637	1632.87
7069	f1	12	UNLOADING	1632.87	1643.76
7070	f1	12	TRANSPORTING	1643.76	1653.798
7071	f1	12	LOADING	1653.798	1664.39
7072	f1	12	BUSY	1664.39	1675.046
7073	f1	12	UNLOADING	1675.046	1685.165
7074	f1	12	TRANSPORTING	1685.165	1695.818
7075	f1	12	IDLE	1695.818	1977.575
7076	f1	12	SETUP	1977.575	1987.782
7077	f1	12	LOADING	1987.782	1998.157
7078	f1	12	BUSY	1998.157	2055.705
7079	f1	12	UNLOADING	2055.705	2066.039
7080	f1	12	TRANSPORTING	2066.039	2076.482
7081	f1	12	LOADING	2076.482	2086.986
7082	f1	12	BUSY	2086.986	2147.481
7083	f1	12	UNLOADING	2147.481	2158.111
7084	f1	12	TRANSPORTING	2158.111	2169.021
7085	f1	12	IDLE	2169.021	2288.016
7086	f1	12	LOADING	2288.016	2298.524
7087	f1	12	BUSY	2298.524	2356.227
7088	f1	12	UNLOADING	2356.227	2366.656
7089	f1	12	TRANSPORTING	2366.656	2376.964
7090	f1	12	LOADING	2376.964	2387.681
7091	f1	12	BUSY	2387.681	2447.974
7092	f1	12	UNLOADING	2447.974	2458.184
7093	f1	12	TRANSPORTING	2458.184	2468.356
7094	f1	12	IDLE	2468.356	2571.485
7095	f1	12	SETUP	2571.485	2582.041
7096	f1	12	LOADING	2582.041	2592.628
7097	f1	12	BUSY	2592.628	2603.418
7098	f1	12	UNLOADING	2603.418	2614.117
7099	f1	12	TRANSPORTING	2614.117	2624.321
7100	f1	12	LOADING	2624.321	2634.576
7101	f1	12	BUSY	2634.576	2645.354
7102	f1	12	UNLOADING	2645.354	2655.579
7103	f1	12	TRANSPORTING	2655.579	2666.562
7104	f1	12	IDLE	2666.562	2909.356
7105	f1	12	LOADING	2909.356	2920.16
7106	f1	12	BUSY	2920.16	2930.996
7107	f1	12	UNLOADING	2930.996	2941.159
7108	f1	12	TRANSPORTING	2941.159	2951.797
7109	f1	12	LOADING	2951.797	2961.805
7110	f1	12	BUSY	2961.805	2972.436
7111	f1	12	UNLOADING	2972.436	2982.644
7112	f1	12	TRANSPORTING	2982.644	2993.525
7113	f1	12	IDLE	2993.525	3272.833
7114	f1	12	SETUP	3272.833	3283.556
7115	f1	12	LOADING	3283.556	3294.066
7116	f1	12	BUSY	3294.066	3354.495
7117	f1	12	UNLOADING	3354.495	3364.648
7118	f1	12	TRANSPORTING	3364.648	3375.359
7119	f1	12	LOADING	3375.359	3386.183
7120	f1	12	BUSY	3386.183	3441.863
7121	f1	12	UNLOADING	3441.863	3452.48
7122	f1	12	TRANSPORTING	3452.48	3462.962
7123	f1	12	IDLE	3462.962	3562.998
7124	f1	12	LOADING	3562.998	3573.098
7125	f1	12	BUSY	3573.098	3631.492
7126	f1	12	UNLOADING	3631.492	3641.521
7127	f1	12	TRANSPORTING	3641.521	3652.112
7128	f1	12	IDLE	3652.112	3771.942
7129	f1	12	SETUP	3771.942	3782.016
7130	f1	12	LOADING	3782.016	3792.696
7131	f1	12	BUSY	3792.696	3802.976
7132	f1	12	UNLOADING	3802.976	3813.58
7133	f1	12	TRANSPORTING	3813.58	3824.43
7134	f1	12	IDLE	3824.43	3866.191
7135	f1	12	LOADING	3866.191	3876.545
7136	f1	12	BUSY	3876.545	3887.144
7137	f1	12	UNLOADING	3887.144	3897.436
7138	f1	12	TRANSPORTING	3897.436	3908.312
7139	f1	12	IDLE	3908.312	4111.405
7140	f1	12	LOADING	4111.405	4122.149
7141	f1	12	BUSY	4122.149	4132.572
7142	f1	12	UNLOADING	4132.572	4142.948
7143	f1	12	TRANSPORTING	4142.948	4153.219
7144	f1	12	IDLE	4153.219	7117.527
7145	g1	12	IDLE	0	382.212
7146	g1	12	SETUP	382.212	394.704
7147	g1	12	LOADING	394.704	404.911
7148	g1	12	BUSY	404.911	461.741
7149	g1	12	UNLOADING	461.741	472.709
7150	g1	12	TRANSPORTING	472.709	482.715
7151	g1	12	LOADING	482.715	493.679
7152	g1	12	BUSY	493.679	553.848
7153	g1	12	UNLOADING	553.848	564.795
7154	g1	12	TRANSPORTING	564.795	575.732
7155	g1	12	IDLE	575.732	681.45
7156	g1	12	LOADING	681.45	691.847
7157	g1	12	BUSY	691.847	748.759
7158	g1	12	UNLOADING	748.759	759.053
7159	g1	12	TRANSPORTING	759.053	769.559
7160	g1	12	LOADING	769.559	779.675
7161	g1	12	BUSY	779.675	838.913
7162	g1	12	UNLOADING	838.913	849.573
7163	g1	12	TRANSPORTING	849.573	859.73
7164	g1	12	IDLE	859.73	959.492
7165	g1	12	SETUP	959.492	969.632
7166	g1	12	LOADING	969.632	980.327
7167	g1	12	BUSY	980.327	991.132
7168	g1	12	UNLOADING	991.132	1001.137
7169	g1	12	TRANSPORTING	1001.137	1011.66
7170	g1	12	SETUP	1011.66	1021.802
7171	g1	12	LOADING	1021.802	1032.284
7172	g1	12	BUSY	1032.284	1090.279
7173	g1	12	UNLOADING	1090.279	1100.856
7174	g1	12	TRANSPORTING	1100.856	1111.061
7175	g1	12	IDLE	1111.061	1272.27
7176	g1	12	SETUP	1272.27	1282.455
7177	g1	12	LOADING	1282.455	1292.466
7178	g1	12	BUSY	1292.466	1302.627
7179	g1	12	UNLOADING	1302.627	1312.805
7180	g1	12	TRANSPORTING	1312.805	1323.345
7181	g1	12	LOADING	1323.345	1334.319
7182	g1	12	BUSY	1334.319	1344.564
7183	g1	12	UNLOADING	1344.564	1354.959
7184	g1	12	TRANSPORTING	1354.959	1365.176
7185	g1	12	IDLE	1365.176	1612.205
7186	g1	12	LOADING	1612.205	1622.637
7187	g1	12	BUSY	1622.637	1632.87
7188	g1	12	UNLOADING	1632.87	1643.76
7189	g1	12	TRANSPORTING	1643.76	1653.798
7190	g1	12	LOADING	1653.798	1664.39
7191	g1	12	BUSY	1664.39	1675.046
7192	g1	12	UNLOADING	1675.046	1685.165
7193	g1	12	TRANSPORTING	1685.165	1695.818
7194	g1	12	IDLE	1695.818	1977.575
7195	g1	12	SETUP	1977.575	1987.782
7196	g1	12	LOADING	1987.782	1998.157
7197	g1	12	BUSY	1998.157	2055.705
7198	g1	12	UNLOADING	2055.705	2066.039
7199	g1	12	TRANSPORTING	2066.039	2076.482
7200	g1	12	LOADING	2076.482	2086.986
7201	g1	12	BUSY	2086.986	2147.481
7202	g1	12	UNLOADING	2147.481	2158.111
7203	g1	12	TRANSPORTING	2158.111	2169.021
7204	g1	12	IDLE	2169.021	2288.016
7205	g1	12	LOADING	2288.016	2298.524
7206	g1	12	BUSY	2298.524	2356.227
7207	g1	12	UNLOADING	2356.227	2366.656
7208	g1	12	TRANSPORTING	2366.656	2376.964
7209	g1	12	LOADING	2376.964	2387.681
7210	g1	12	BUSY	2387.681	2447.974
7211	g1	12	UNLOADING	2447.974	2458.184
7212	g1	12	TRANSPORTING	2458.184	2468.356
7213	g1	12	IDLE	2468.356	2571.485
7214	g1	12	SETUP	2571.485	2582.041
7215	g1	12	LOADING	2582.041	2592.628
7216	g1	12	BUSY	2592.628	2603.418
7217	g1	12	UNLOADING	2603.418	2614.117
7218	g1	12	TRANSPORTING	2614.117	2624.321
7219	g1	12	LOADING	2624.321	2634.576
7220	g1	12	BUSY	2634.576	2645.354
7221	g1	12	UNLOADING	2645.354	2655.579
7222	g1	12	TRANSPORTING	2655.579	2666.562
7223	g1	12	IDLE	2666.562	2909.356
7224	g1	12	LOADING	2909.356	2920.16
7225	g1	12	BUSY	2920.16	2930.996
7226	g1	12	UNLOADING	2930.996	2941.159
7227	g1	12	TRANSPORTING	2941.159	2951.797
7228	g1	12	LOADING	2951.797	2961.805
7229	g1	12	BUSY	2961.805	2972.436
7230	g1	12	UNLOADING	2972.436	2982.644
7231	g1	12	TRANSPORTING	2982.644	2993.525
7232	g1	12	IDLE	2993.525	3272.833
7233	g1	12	SETUP	3272.833	3283.556
7234	g1	12	LOADING	3283.556	3294.066
7235	g1	12	BUSY	3294.066	3354.495
7236	g1	12	UNLOADING	3354.495	3364.648
7237	g1	12	TRANSPORTING	3364.648	3375.359
7238	g1	12	LOADING	3375.359	3386.183
7239	g1	12	BUSY	3386.183	3441.863
7240	g1	12	UNLOADING	3441.863	3452.48
7241	g1	12	TRANSPORTING	3452.48	3462.962
7242	g1	12	IDLE	3462.962	3562.998
7243	g1	12	LOADING	3562.998	3573.098
7244	g1	12	BUSY	3573.098	3631.492
7245	g1	12	UNLOADING	3631.492	3641.521
7246	g1	12	TRANSPORTING	3641.521	3652.112
7247	g1	12	IDLE	3652.112	3771.942
7248	g1	12	SETUP	3771.942	3782.016
7249	g1	12	LOADING	3782.016	3792.696
7250	g1	12	BUSY	3792.696	3802.976
7251	g1	12	UNLOADING	3802.976	3813.58
7252	g1	12	TRANSPORTING	3813.58	3824.43
7253	g1	12	IDLE	3824.43	3866.191
7254	g1	12	LOADING	3866.191	3876.545
7255	g1	12	BUSY	3876.545	3887.144
7256	g1	12	UNLOADING	3887.144	3897.436
7257	g1	12	TRANSPORTING	3897.436	3908.312
7258	g1	12	IDLE	3908.312	4111.405
7259	g1	12	LOADING	4111.405	4122.149
7260	g1	12	BUSY	4122.149	4132.572
7261	g1	12	UNLOADING	4132.572	4142.948
7262	g1	12	TRANSPORTING	4142.948	4153.219
7263	g1	12	IDLE	4153.219	7117.527
7264	a2	12	IDLE	0	1011.66
7265	a2	12	LOADING	1011.66	1033.122
7266	a2	12	BUSY	1033.122	1267.349
7267	a2	12	UNLOADING	1267.349	1311.108
7268	a2	12	TRANSPORTING	1311.108	1313.167
7269	a2	12	IDLE	1313.167	1323.345
7270	a2	12	LOADING	1323.345	1343.659
7271	a2	12	BUSY	1343.659	1577.168
7272	a2	12	UNLOADING	1577.168	1620.144
7273	a2	12	TRANSPORTING	1620.144	1622.185
7274	a2	12	IDLE	1622.185	1653.798
7275	a2	12	LOADING	1653.798	1674.154
7276	a2	12	BUSY	1674.154	1911.313
7277	a2	12	UNLOADING	1911.313	1952.246
7278	a2	12	TRANSPORTING	1952.246	1954.27
7279	a2	12	LOADING	1954.27	1975.196
7280	a2	12	BUSY	1975.196	2241.498
7281	a2	12	UNLOADING	2241.498	2283.529
7282	a2	12	TRANSPORTING	2283.529	2285.721
7283	a2	12	IDLE	2285.721	2356.226
7284	a2	12	LOADING	2356.226	2377.402
7285	a2	12	BUSY	2377.402	2650.226
7286	a2	12	UNLOADING	2650.226	2694.159
7287	a2	12	TRANSPORTING	2694.159	2696.161
7288	a2	12	LOADING	2696.161	2717.607
7289	a2	12	BUSY	2717.607	2954.071
7290	a2	12	UNLOADING	2954.071	2996.539
7291	a2	12	TRANSPORTING	2996.539	2998.657
7292	a2	12	LOADING	2998.657	3019.865
7293	a2	12	BUSY	3019.865	3263.982
7294	a2	12	UNLOADING	3263.982	3305.675
7295	a2	12	TRANSPORTING	3305.675	3307.684
7296	a2	12	IDLE	3307.684	3430.948
7297	a2	12	LOADING	3430.948	3452.476
7298	a2	12	BUSY	3452.476	3732.955
7299	a2	12	UNLOADING	3732.955	3776.584
7300	a2	12	TRANSPORTING	3776.584	3778.706
7301	a2	12	IDLE	3778.706	3824.43
7302	a2	12	LOADING	3824.43	3845.357
7303	a2	12	BUSY	3845.357	4074.345
7304	a2	12	UNLOADING	4074.345	4116.921
7305	a2	12	TRANSPORTING	4116.921	4119.048
7306	a2	12	IDLE	4119.048	4153.219
7307	a2	12	LOADING	4153.219	4173.304
7308	a2	12	BUSY	4173.304	4406.823
7309	a2	12	UNLOADING	4406.823	4448.089
7310	a2	12	TRANSPORTING	4448.089	4450.162
7311	a2	12	IDLE	4450.162	4503.156
7312	a2	12	LOADING	4503.156	4523.418
7313	a2	12	BUSY	4523.418	4789.752
7314	a2	12	UNLOADING	4789.752	4832.877
7315	a2	12	TRANSPORTING	4832.877	4834.903
7316	a2	12	IDLE	4834.903	5253.212
7317	a2	12	LOADING	5253.212	5273.713
7318	a2	12	BUSY	5273.713	5547.168
7319	a2	12	UNLOADING	5547.168	5590.487
7320	a2	12	TRANSPORTING	5590.487	5592.675
7321	a2	12	IDLE	5592.675	5717.854
7322	a2	12	LOADING	5717.854	5739.568
7323	a2	12	BUSY	5739.568	6004.48
7324	a2	12	UNLOADING	6004.48	6046.917
7325	a2	12	TRANSPORTING	6046.917	6048.94
7326	a2	12	IDLE	6048.94	6169.798
7327	a2	12	LOADING	6169.798	6190.987
7328	a2	12	BUSY	6190.987	6459.118
7329	a2	12	UNLOADING	6459.118	6501.453
7330	a2	12	TRANSPORTING	6501.453	6503.542
7331	a2	12	IDLE	6503.542	6624.019
7332	a2	12	LOADING	6624.019	6645.651
7333	a2	12	BUSY	6645.651	6912.213
7334	a2	12	UNLOADING	6912.213	6954.997
7335	a2	12	TRANSPORTING	6954.997	6957.014
7336	a2	12	IDLE	6957.014	7117.527
7337	b2	12	IDLE	0	1365.176
7338	b2	12	LOADING	1365.176	1386.638
7339	b2	12	BUSY	1386.638	1620.865
7340	b2	12	UNLOADING	1620.865	1664.624
7341	b2	12	TRANSPORTING	1664.624	1666.683
7342	b2	12	IDLE	1666.683	1695.818
7343	b2	12	LOADING	1695.818	1716.131
7344	b2	12	BUSY	1716.131	1949.641
7345	b2	12	UNLOADING	1949.641	1992.617
7346	b2	12	TRANSPORTING	1992.617	1994.658
7347	b2	12	IDLE	1994.658	2056.255
7348	b2	12	LOADING	2056.255	2076.611
7349	b2	12	BUSY	2076.611	2356.444
7350	b2	12	UNLOADING	2356.444	2397.377
7351	b2	12	TRANSPORTING	2397.377	2399.401
7352	b2	12	IDLE	2399.401	2624.321
7353	b2	12	LOADING	2624.321	2645.248
7354	b2	12	BUSY	2645.248	2877.754
7355	b2	12	UNLOADING	2877.754	2919.785
7356	b2	12	TRANSPORTING	2919.785	2921.977
7357	b2	12	IDLE	2921.977	2951.797
7358	b2	12	LOADING	2951.797	2972.972
7359	b2	12	BUSY	2972.972	3215.729
7360	b2	12	UNLOADING	3215.729	3259.661
7361	b2	12	TRANSPORTING	3259.661	3261.663
7362	b2	12	LOADING	3261.663	3283.11
7363	b2	12	BUSY	3283.11	3563.281
7364	b2	12	UNLOADING	3563.281	3605.749
7365	b2	12	TRANSPORTING	3605.749	3607.867
7366	b2	12	IDLE	3607.867	3727.329
7367	b2	12	LOADING	3727.329	3748.537
7368	b2	12	BUSY	3748.537	4012.559
7369	b2	12	UNLOADING	4012.559	4054.252
7370	b2	12	TRANSPORTING	4054.252	4056.261
7371	b2	12	LOADING	4056.261	4077.789
7372	b2	12	BUSY	4077.789	4312.412
7373	b2	12	UNLOADING	4312.412	4356.041
7374	b2	12	TRANSPORTING	4356.041	4358.162
7375	b2	12	IDLE	4358.162	4797.777
7376	b2	12	LOADING	4797.777	4818.705
7377	b2	12	BUSY	4818.705	5090.946
7378	b2	12	UNLOADING	5090.946	5133.522
7379	b2	12	TRANSPORTING	5133.522	5135.648
7380	b2	12	IDLE	5135.648	7117.527
7381	c2	12	IDLE	0	1313.167
7382	c2	12	LOADING	1313.167	1329.264
7383	c2	12	BUSY	1329.264	1360.494
7384	c2	12	UNLOADING	1360.494	1375.805
7385	c2	12	TRANSPORTING	1375.805	1377.872
7386	c2	12	IDLE	1377.872	1622.185
7387	c2	12	LOADING	1622.185	1638.637
7388	c2	12	BUSY	1638.637	1668.655
7389	c2	12	UNLOADING	1668.655	1685.101
7390	c2	12	TRANSPORTING	1685.101	1687.289
7391	c2	12	LOADING	1687.289	1703.709
7392	c2	12	BUSY	1703.709	1736.521
7393	c2	12	UNLOADING	1736.521	1752.116
7394	c2	12	TRANSPORTING	1752.116	1754.186
7395	c2	12	IDLE	1754.186	1954.27
7396	c2	12	LOADING	1954.27	1969.711
7397	c2	12	BUSY	1969.711	2001.23
7398	c2	12	UNLOADING	2001.23	2016.404
7399	c2	12	TRANSPORTING	2016.404	2018.558
7400	c2	12	LOADING	2018.558	2034.548
7401	c2	12	BUSY	2034.548	2065.018
7402	c2	12	UNLOADING	2065.018	2080.586
7403	c2	12	TRANSPORTING	2080.586	2082.614
7404	c2	12	IDLE	2082.614	2290.656
7405	c2	12	LOADING	2290.656	2306.698
7406	c2	12	BUSY	2306.698	2339.114
7407	c2	12	UNLOADING	2339.114	2354.122
7408	c2	12	TRANSPORTING	2354.122	2356.226
7409	c2	12	IDLE	2356.226	2921.977
7410	c2	12	LOADING	2921.977	2938.093
7411	c2	12	BUSY	2938.093	2968.519
7412	c2	12	UNLOADING	2968.519	2984.242
7413	c2	12	TRANSPORTING	2984.242	2986.351
7414	c2	12	IDLE	2986.351	2998.657
7415	c2	12	LOADING	2998.657	3014.523
7416	c2	12	BUSY	3014.523	3045.137
7417	c2	12	UNLOADING	3045.137	3061.072
7418	c2	12	TRANSPORTING	3061.072	3063.109
7419	c2	12	IDLE	3063.109	3064.86
7420	c2	12	LOADING	3064.86	3079.876
7421	c2	12	BUSY	3079.876	3110.359
7422	c2	12	UNLOADING	3110.359	3125.626
7423	c2	12	TRANSPORTING	3125.626	3127.734
7424	c2	12	IDLE	3127.734	3261.663
7425	c2	12	LOADING	3261.663	3278.124
7426	c2	12	BUSY	3278.124	3308.86
7427	c2	12	UNLOADING	3308.86	3324.452
7428	c2	12	TRANSPORTING	3324.452	3326.495
7429	c2	12	IDLE	3326.495	3366.258
7430	c2	12	LOADING	3366.258	3381.906
7431	c2	12	BUSY	3381.906	3412.606
7432	c2	12	UNLOADING	3412.606	3428.941
7433	c2	12	TRANSPORTING	3428.941	3430.948
7434	c2	12	IDLE	3430.948	3662.164
7435	c2	12	LOADING	3662.164	3678.053
7436	c2	12	BUSY	3678.053	3710.018
7437	c2	12	UNLOADING	3710.018	3725.198
7438	c2	12	TRANSPORTING	3725.198	3727.329
7439	c2	12	IDLE	3727.329	4119.048
7440	c2	12	LOADING	4119.048	4135.524
7441	c2	12	BUSY	4135.524	4166.144
7442	c2	12	UNLOADING	4166.144	4181.706
7443	c2	12	TRANSPORTING	4181.706	4183.799
7444	c2	12	IDLE	4183.799	4358.162
7445	c2	12	LOADING	4358.162	4373.663
7446	c2	12	BUSY	4373.663	4404.992
7447	c2	12	UNLOADING	4404.992	4420.749
7448	c2	12	TRANSPORTING	4420.749	4422.948
7449	c2	12	IDLE	4422.948	4436.622
7450	c2	12	LOADING	4436.622	4452.567
7451	c2	12	BUSY	4452.567	4485.296
7452	c2	12	UNLOADING	4485.296	4501.057
7453	c2	12	TRANSPORTING	4501.057	4503.156
7454	c2	12	IDLE	4503.156	4732.941
7455	c2	12	LOADING	4732.941	4748.584
7456	c2	12	BUSY	4748.584	4779.509
7457	c2	12	UNLOADING	4779.509	4795.585
7458	c2	12	TRANSPORTING	4795.585	4797.777
7459	c2	12	IDLE	4797.777	5189.445
7460	c2	12	LOADING	5189.445	5204.76
7461	c2	12	BUSY	5204.76	5235.278
7462	c2	12	UNLOADING	5235.278	5251.101
7463	c2	12	TRANSPORTING	5251.101	5253.212
7464	c2	12	IDLE	5253.212	5651.515
7465	c2	12	LOADING	5651.515	5667.397
7466	c2	12	BUSY	5667.397	5699.764
7467	c2	12	UNLOADING	5699.764	5715.813
7468	c2	12	TRANSPORTING	5715.813	5717.854
7469	c2	12	IDLE	5717.854	6104.548
7470	c2	12	LOADING	6104.548	6119.93
7471	c2	12	BUSY	6119.93	6152.264
7472	c2	12	UNLOADING	6152.264	6167.601
7473	c2	12	TRANSPORTING	6167.601	6169.798
7474	c2	12	IDLE	6169.798	6557.933
7475	c2	12	LOADING	6557.933	6574.138
7476	c2	12	BUSY	6574.138	6606.647
7477	c2	12	UNLOADING	6606.647	6621.892
7478	c2	12	TRANSPORTING	6621.892	6624.019
7479	c2	12	IDLE	6624.019	7117.527
7480	d2	12	IDLE	0	1666.683
7481	d2	12	LOADING	1666.683	1682.78
7482	d2	12	BUSY	1682.78	1714.01
7483	d2	12	UNLOADING	1714.01	1729.321
7484	d2	12	TRANSPORTING	1729.321	1731.388
7485	d2	12	IDLE	1731.388	1991.152
7486	d2	12	LOADING	1991.152	2007.603
7487	d2	12	BUSY	2007.603	2037.622
7488	d2	12	UNLOADING	2037.622	2054.067
7489	d2	12	TRANSPORTING	2054.067	2056.255
7490	d2	12	IDLE	2056.255	3307.684
7491	d2	12	LOADING	3307.684	3324.104
7492	d2	12	BUSY	3324.104	3356.916
7493	d2	12	UNLOADING	3356.916	3372.511
7494	d2	12	TRANSPORTING	3372.511	3374.581
7495	d2	12	IDLE	3374.581	4450.162
7496	d2	12	LOADING	4450.162	4465.603
7497	d2	12	BUSY	4465.603	4497.123
7498	d2	12	UNLOADING	4497.123	4512.297
7499	d2	12	TRANSPORTING	4512.297	4514.451
7500	d2	12	IDLE	4514.451	7117.527
7501	e2	12	IDLE	0	1377.872
7502	e2	12	SETUP	1377.872	1390.364
7503	e2	12	LOADING	1390.364	1400.572
7504	e2	12	BUSY	1400.572	1457.402
7505	e2	12	UNLOADING	1457.402	1468.369
7506	e2	12	TRANSPORTING	1468.369	1478.376
7507	e2	12	SETUP	1478.376	1490.868
7508	e2	12	LOADING	1490.868	1501.807
7509	e2	12	BUSY	1501.807	1562.017
7510	e2	12	UNLOADING	1562.017	1572.954
7511	e2	12	TRANSPORTING	1572.954	1583.351
7512	e2	12	SETUP	1583.351	1595.843
7513	e2	12	LOADING	1595.843	1606.137
7514	e2	12	BUSY	1606.137	1663.923
7515	e2	12	UNLOADING	1663.923	1674.039
7516	e2	12	TRANSPORTING	1674.039	1684.81
7517	e2	12	IDLE	1684.81	1687.289
7518	e2	12	SETUP	1687.289	1699.781
7519	e2	12	LOADING	1699.781	1709.937
7520	e2	12	BUSY	1709.937	1767.018
7521	e2	12	UNLOADING	1767.018	1777.157
7522	e2	12	TRANSPORTING	1777.157	1787.852
7523	e2	12	SETUP	1787.852	1800.344
7524	e2	12	LOADING	1800.344	1810.349
7525	e2	12	BUSY	1810.349	1868.227
7526	e2	12	UNLOADING	1868.227	1878.971
7527	e2	12	TRANSPORTING	1878.971	1889.113
7528	e2	12	SETUP	1889.113	1901.605
7529	e2	12	LOADING	1901.605	1912.149
7530	e2	12	BUSY	1912.149	1970.323
7531	e2	12	UNLOADING	1970.323	1980.528
7532	e2	12	TRANSPORTING	1980.528	1991.152
7533	e2	12	SETUP	1991.152	2003.644
7534	e2	12	LOADING	2003.644	2013.654
7535	e2	12	BUSY	2013.654	2069.54
7536	e2	12	UNLOADING	2069.54	2079.718
7537	e2	12	TRANSPORTING	2079.718	2090.259
7538	e2	12	SETUP	2090.259	2102.751
7539	e2	12	LOADING	2102.751	2112.996
7540	e2	12	BUSY	2112.996	2170.166
7541	e2	12	UNLOADING	2170.166	2180.384
7542	e2	12	TRANSPORTING	2180.384	2190.816
7543	e2	12	SETUP	2190.816	2203.308
7544	e2	12	LOADING	2203.308	2214.198
7545	e2	12	BUSY	2214.198	2269.408
7546	e2	12	UNLOADING	2269.408	2280.001
7547	e2	12	TRANSPORTING	2280.001	2290.656
7548	e2	12	SETUP	2290.656	2301.308
7549	e2	12	LOADING	2301.308	2312.293
7550	e2	12	BUSY	2312.293	2322.499
7551	e2	12	UNLOADING	2322.499	2332.874
7552	e2	12	TRANSPORTING	2332.874	2343.337
7553	e2	12	SETUP	2343.337	2353.99
7554	e2	12	LOADING	2353.99	2364.433
7555	e2	12	BUSY	2364.433	2374.937
7556	e2	12	UNLOADING	2374.937	2385.936
7557	e2	12	TRANSPORTING	2385.936	2396.567
7558	e2	12	SETUP	2396.567	2407.219
7559	e2	12	LOADING	2407.219	2417.727
7560	e2	12	BUSY	2417.727	2428.218
7561	e2	12	UNLOADING	2428.218	2438.647
7562	e2	12	TRANSPORTING	2438.647	2448.955
7563	e2	12	SETUP	2448.955	2459.608
7564	e2	12	LOADING	2459.608	2470.57
7565	e2	12	BUSY	2470.57	2480.779
7566	e2	12	UNLOADING	2480.779	2490.952
7567	e2	12	TRANSPORTING	2490.952	2501.501
7568	e2	12	SETUP	2501.501	2512.154
7569	e2	12	LOADING	2512.154	2522.741
7570	e2	12	BUSY	2522.741	2533.531
7571	e2	12	UNLOADING	2533.531	2544.23
7572	e2	12	TRANSPORTING	2544.23	2554.434
7573	e2	12	SETUP	2554.434	2565.087
7574	e2	12	LOADING	2565.087	2575.865
7575	e2	12	BUSY	2575.865	2586.09
7576	e2	12	UNLOADING	2586.09	2597.073
7577	e2	12	TRANSPORTING	2597.073	2607.876
7578	e2	12	SETUP	2607.876	2618.039
7579	e2	12	LOADING	2618.039	2628.677
7580	e2	12	BUSY	2628.677	2683.725
7581	e2	12	UNLOADING	2683.725	2694.356
7582	e2	12	TRANSPORTING	2694.356	2704.564
7583	e2	12	SETUP	2704.564	2715.271
7584	e2	12	LOADING	2715.271	2725.995
7585	e2	12	BUSY	2725.995	2736.504
7586	e2	12	UNLOADING	2736.504	2747.491
7587	e2	12	TRANSPORTING	2747.491	2757.645
7588	e2	12	SETUP	2757.645	2768.352
7589	e2	12	LOADING	2768.352	2779.176
7590	e2	12	BUSY	2779.176	2789.299
7591	e2	12	UNLOADING	2789.299	2799.916
7592	e2	12	TRANSPORTING	2799.916	2810.398
7593	e2	12	SETUP	2810.398	2821.105
7594	e2	12	LOADING	2821.105	2831.722
7595	e2	12	BUSY	2831.722	2841.75
7596	e2	12	UNLOADING	2841.75	2852.342
7597	e2	12	TRANSPORTING	2852.342	2862.415
7598	e2	12	SETUP	2862.415	2873.095
7599	e2	12	LOADING	2873.095	2883.375
7600	e2	12	BUSY	2883.375	2941.697
7601	e2	12	UNLOADING	2941.697	2952.546
7602	e2	12	TRANSPORTING	2952.546	2962.9
7603	e2	12	SETUP	2962.9	2973.58
7604	e2	12	LOADING	2973.58	2983.872
7605	e2	12	BUSY	2983.872	3043.693
7606	e2	12	UNLOADING	3043.693	3054.437
7607	e2	12	TRANSPORTING	3054.437	3064.86
7608	e2	12	SETUP	3064.86	3075.54
7609	e2	12	LOADING	3075.54	3085.811
7610	e2	12	BUSY	3085.811	3144.825
7611	e2	12	UNLOADING	3144.825	3155.712
7612	e2	12	TRANSPORTING	3155.712	3165.756
7613	e2	12	SETUP	3165.756	3176.436
7614	e2	12	LOADING	3176.436	3187.298
7615	e2	12	BUSY	3187.298	3247.259
7616	e2	12	UNLOADING	3247.259	3257.321
7617	e2	12	TRANSPORTING	3257.321	3268.085
7618	e2	12	SETUP	3268.085	3278.765
7619	e2	12	LOADING	3278.765	3289.764
7620	e2	12	BUSY	3289.764	3345.105
7621	e2	12	UNLOADING	3345.105	3355.691
7622	e2	12	TRANSPORTING	3355.691	3366.258
7623	e2	12	SETUP	3366.258	3376.938
7624	e2	12	LOADING	3376.938	3387.845
7625	e2	12	BUSY	3387.845	3444.201
7626	e2	12	UNLOADING	3444.201	3454.45
7627	e2	12	TRANSPORTING	3454.45	3465.157
7628	e2	12	SETUP	3465.157	3475.836
7629	e2	12	LOADING	3475.836	3486.444
7630	e2	12	BUSY	3486.444	3543.179
7631	e2	12	UNLOADING	3543.179	3553.203
7632	e2	12	TRANSPORTING	3553.203	3563.654
7633	e2	12	SETUP	3563.654	3574.334
7634	e2	12	LOADING	3574.334	3584.798
7635	e2	12	BUSY	3584.798	3640.773
7636	e2	12	UNLOADING	3640.773	3651.449
7637	e2	12	TRANSPORTING	3651.449	3662.164
7638	e2	12	SETUP	3662.164	3673.093
7639	e2	12	LOADING	3673.093	3683.683
7640	e2	12	BUSY	3683.683	3694.327
7641	e2	12	UNLOADING	3694.327	3704.438
7642	e2	12	TRANSPORTING	3704.438	3715.212
7643	e2	12	SETUP	3715.212	3726.142
7644	e2	12	LOADING	3726.142	3737.022
7645	e2	12	BUSY	3737.022	3747.653
7646	e2	12	UNLOADING	3747.653	3758.581
7647	e2	12	TRANSPORTING	3758.581	3768.778
7648	e2	12	SETUP	3768.778	3779.707
7649	e2	12	LOADING	3779.707	3789.865
7650	e2	12	BUSY	3789.865	3799.907
7651	e2	12	UNLOADING	3799.907	3810.286
7652	e2	12	TRANSPORTING	3810.286	3821.072
7653	e2	12	SETUP	3821.072	3832.001
7654	e2	12	LOADING	3832.001	3842.112
7655	e2	12	BUSY	3842.112	3852.874
7656	e2	12	UNLOADING	3852.874	3862.904
7657	e2	12	TRANSPORTING	3862.904	3873.221
7658	e2	12	SETUP	3873.221	3884.15
7659	e2	12	LOADING	3884.15	3894.576
7660	e2	12	BUSY	3894.576	3904.977
7661	e2	12	UNLOADING	3904.977	3915.72
7662	e2	12	TRANSPORTING	3915.72	3926.086
7663	e2	12	SETUP	3926.086	3937.015
7664	e2	12	LOADING	3937.015	3947.337
7665	e2	12	BUSY	3947.337	3957.85
7666	e2	12	UNLOADING	3957.85	3968.329
7667	e2	12	TRANSPORTING	3968.329	3978.46
7668	e2	12	SETUP	3978.46	3988.904
7669	e2	12	LOADING	3988.904	3999.596
7670	e2	12	BUSY	3999.596	4058.551
7671	e2	12	UNLOADING	4058.551	4069.329
7672	e2	12	TRANSPORTING	4069.329	4079.617
7673	e2	12	SETUP	4079.617	4090.583
7674	e2	12	LOADING	4090.583	4101.58
7675	e2	12	BUSY	4101.58	4111.819
7676	e2	12	UNLOADING	4111.819	4122.264
7677	e2	12	TRANSPORTING	4122.264	4132.394
7678	e2	12	SETUP	4132.394	4143.361
7679	e2	12	LOADING	4143.361	4154.017
7680	e2	12	BUSY	4154.017	4164.589
7681	e2	12	UNLOADING	4164.589	4175.145
7682	e2	12	TRANSPORTING	4175.145	4185.395
7683	e2	12	SETUP	4185.395	4196.361
7684	e2	12	LOADING	4196.361	4207.085
7685	e2	12	BUSY	4207.085	4217.862
7686	e2	12	UNLOADING	4217.862	4228.104
7687	e2	12	TRANSPORTING	4228.104	4238.28
7688	e2	12	SETUP	4238.28	4249.11
7689	e2	12	LOADING	4249.11	4259.712
7690	e2	12	BUSY	4259.712	4318.22
7691	e2	12	UNLOADING	4318.22	4328.524
7692	e2	12	TRANSPORTING	4328.524	4338.589
7693	e2	12	SETUP	4338.589	4349.419
7694	e2	12	LOADING	4349.419	4359.685
7695	e2	12	BUSY	4359.685	4415.946
7696	e2	12	UNLOADING	4415.946	4426.25
7697	e2	12	TRANSPORTING	4426.25	4436.622
7698	e2	12	SETUP	4436.622	4447.451
7699	e2	12	LOADING	4447.451	4458.258
7700	e2	12	BUSY	4458.258	4515.396
7701	e2	12	UNLOADING	4515.396	4525.662
7702	e2	12	TRANSPORTING	4525.662	4535.694
7703	e2	12	SETUP	4535.694	4546.524
7704	e2	12	LOADING	4546.524	4556.598
7705	e2	12	BUSY	4556.598	4614.948
7706	e2	12	UNLOADING	4614.948	4625.127
7707	e2	12	TRANSPORTING	4625.127	4635.157
7708	e2	12	SETUP	4635.157	4645.986
7709	e2	12	LOADING	4645.986	4656.264
7710	e2	12	BUSY	4656.264	4711.901
7711	e2	12	UNLOADING	4711.901	4722.592
7712	e2	12	TRANSPORTING	4722.592	4732.941
7713	e2	12	SETUP	4732.941	4743.771
7714	e2	12	LOADING	4743.771	4753.938
7715	e2	12	BUSY	4753.938	4812.209
7716	e2	12	UNLOADING	4812.209	4823.019
7717	e2	12	TRANSPORTING	4823.019	4833.534
7718	e2	12	SETUP	4833.534	4844.363
7719	e2	12	LOADING	4844.363	4854.417
7720	e2	12	BUSY	4854.417	4912.751
7721	e2	12	UNLOADING	4912.751	4923.432
7722	e2	12	TRANSPORTING	4923.432	4934.016
7723	e2	12	SETUP	4934.016	4944.962
7724	e2	12	LOADING	4944.962	4955.648
7725	e2	12	BUSY	4955.648	4965.873
7726	e2	12	UNLOADING	4965.873	4976.317
7727	e2	12	TRANSPORTING	4976.317	4987.025
7728	e2	12	SETUP	4987.025	4997.971
7729	e2	12	LOADING	4997.971	5008.63
7730	e2	12	BUSY	5008.63	5018.946
7731	e2	12	UNLOADING	5018.946	5029.762
7732	e2	12	TRANSPORTING	5029.762	5039.917
7733	e2	12	SETUP	5039.917	5050.863
7734	e2	12	LOADING	5050.863	5061.183
7735	e2	12	BUSY	5061.183	5071.733
7736	e2	12	UNLOADING	5071.733	5082.255
7737	e2	12	TRANSPORTING	5082.255	5092.57
7738	e2	12	SETUP	5092.57	5102.665
7739	e2	12	LOADING	5102.665	5113.624
7740	e2	12	BUSY	5113.624	5169.337
7741	e2	12	UNLOADING	5169.337	5179.361
7742	e2	12	TRANSPORTING	5179.361	5189.445
7743	e2	12	SETUP	5189.445	5199.915
7744	e2	12	LOADING	5199.915	5210.735
7745	e2	12	BUSY	5210.735	5221.704
7746	e2	12	UNLOADING	5221.704	5232.054
7747	e2	12	TRANSPORTING	5232.054	5242.327
7748	e2	12	SETUP	5242.327	5252.797
7749	e2	12	LOADING	5252.797	5263.591
7750	e2	12	BUSY	5263.591	5273.691
7751	e2	12	UNLOADING	5273.691	5284.51
7752	e2	12	TRANSPORTING	5284.51	5295.258
7753	e2	12	SETUP	5295.258	5305.728
7754	e2	12	LOADING	5305.728	5315.836
7755	e2	12	BUSY	5315.836	5326.602
7756	e2	12	UNLOADING	5326.602	5336.811
7757	e2	12	TRANSPORTING	5336.811	5347.756
7758	e2	12	SETUP	5347.756	5358.503
7759	e2	12	LOADING	5358.503	5369.139
7760	e2	12	BUSY	5369.139	5429.301
7761	e2	12	UNLOADING	5429.301	5439.395
7762	e2	12	TRANSPORTING	5439.395	5450.355
7763	e2	12	SETUP	5450.355	5461.101
7764	e2	12	LOADING	5461.101	5471.316
7765	e2	12	BUSY	5471.316	5530.902
7766	e2	12	UNLOADING	5530.902	5541.158
7767	e2	12	TRANSPORTING	5541.158	5551.798
7768	e2	12	SETUP	5551.798	5562.545
7769	e2	12	LOADING	5562.545	5573.347
7770	e2	12	BUSY	5573.347	5630.885
7771	e2	12	UNLOADING	5630.885	5641.004
7772	e2	12	TRANSPORTING	5641.004	5651.515
7773	e2	12	SETUP	5651.515	5661.572
7774	e2	12	LOADING	5661.572	5672.132
7775	e2	12	BUSY	5672.132	5682.5
7776	e2	12	UNLOADING	5682.5	5693.382
7777	e2	12	TRANSPORTING	5693.382	5704.262
7778	e2	12	SETUP	5704.262	5714.319
7779	e2	12	LOADING	5714.319	5724.39
7780	e2	12	BUSY	5724.39	5734.62
7781	e2	12	UNLOADING	5734.62	5744.842
7782	e2	12	TRANSPORTING	5744.842	5755.488
7783	e2	12	SETUP	5755.488	5765.545
7784	e2	12	LOADING	5765.545	5776.43
7785	e2	12	BUSY	5776.43	5786.974
7786	e2	12	UNLOADING	5786.974	5797.676
7787	e2	12	TRANSPORTING	5797.676	5807.859
7788	e2	12	SETUP	5807.859	5817.899
7789	e2	12	LOADING	5817.899	5828.148
7790	e2	12	BUSY	5828.148	5887.53
7791	e2	12	UNLOADING	5887.53	5898.238
7792	e2	12	TRANSPORTING	5898.238	5908.704
7793	e2	12	SETUP	5908.704	5918.744
7794	e2	12	LOADING	5918.744	5928.826
7795	e2	12	BUSY	5928.826	5986.464
7796	e2	12	UNLOADING	5986.464	5997.425
7797	e2	12	TRANSPORTING	5997.425	6007.663
7798	e2	12	SETUP	6007.663	6017.703
7799	e2	12	LOADING	6017.703	6028.184
7800	e2	12	BUSY	6028.184	6083.546
7801	e2	12	UNLOADING	6083.546	6093.654
7802	e2	12	TRANSPORTING	6093.654	6104.548
7803	e2	12	SETUP	6104.548	6115.347
7804	e2	12	LOADING	6115.347	6125.696
7805	e2	12	BUSY	6125.696	6135.826
7806	e2	12	UNLOADING	6135.826	6146.718
7807	e2	12	TRANSPORTING	6146.718	6157.15
7808	e2	12	SETUP	6157.15	6167.949
7809	e2	12	LOADING	6167.949	6178.619
7810	e2	12	BUSY	6178.619	6189.137
7811	e2	12	UNLOADING	6189.137	6199.691
7812	e2	12	TRANSPORTING	6199.691	6210.608
7813	e2	12	SETUP	6210.608	6221.407
7814	e2	12	LOADING	6221.407	6231.579
7815	e2	12	BUSY	6231.579	6241.712
7816	e2	12	UNLOADING	6241.712	6252.191
7817	e2	12	TRANSPORTING	6252.191	6263.066
7818	e2	12	SETUP	6263.066	6273.595
7819	e2	12	LOADING	6273.595	6284.228
7820	e2	12	BUSY	6284.228	6340.114
7821	e2	12	UNLOADING	6340.114	6350.36
7822	e2	12	TRANSPORTING	6350.36	6361.212
7823	e2	12	SETUP	6361.212	6371.741
7824	e2	12	LOADING	6371.741	6382.631
7825	e2	12	BUSY	6382.631	6437.783
7826	e2	12	UNLOADING	6437.783	6448.395
7827	e2	12	TRANSPORTING	6448.395	6458.685
7828	e2	12	SETUP	6458.685	6469.215
7829	e2	12	LOADING	6469.215	6479.986
7830	e2	12	BUSY	6479.986	6536.963
7831	e2	12	UNLOADING	6536.963	6547.566
7832	e2	12	TRANSPORTING	6547.566	6557.933
7833	e2	12	SETUP	6557.933	6568.817
7834	e2	12	LOADING	6568.817	6579.475
7835	e2	12	BUSY	6579.475	6590.118
7836	e2	12	UNLOADING	6590.118	6600.186
7837	e2	12	TRANSPORTING	6600.186	6610.789
7838	e2	12	SETUP	6610.789	6621.673
7839	e2	12	LOADING	6621.673	6632.204
7840	e2	12	BUSY	6632.204	6643.117
7841	e2	12	UNLOADING	6643.117	6654.06
7842	e2	12	TRANSPORTING	6654.06	6664.995
7843	e2	12	SETUP	6664.995	6675.879
7844	e2	12	LOADING	6675.879	6686.045
7845	e2	12	BUSY	6686.045	6696.967
7846	e2	12	UNLOADING	6696.967	6707.963
7847	e2	12	TRANSPORTING	6707.963	6718.7
7848	e2	12	IDLE	6718.7	6957.014
7849	e2	12	SETUP	6957.014	6967.899
7850	e2	12	LOADING	6967.899	6978.481
7851	e2	12	BUSY	6978.481	6988.928
7852	e2	12	UNLOADING	6988.928	6999.342
7853	e2	12	TRANSPORTING	6999.342	7009.807
7854	e2	12	SETUP	7009.807	7020.692
7855	e2	12	LOADING	7020.692	7031.004
7856	e2	12	BUSY	7031.004	7041.893
7857	e2	12	UNLOADING	7041.893	7052.614
7858	e2	12	TRANSPORTING	7052.614	7063.336
7859	e2	12	SETUP	7063.336	7074.22
7860	e2	12	LOADING	7074.22	7085.188
7861	e2	12	BUSY	7085.188	7095.936
7862	e2	12	UNLOADING	7095.936	7106.677
7863	e2	12	TRANSPORTING	7106.677	7117.527
7864	a1	13	IDLE	0	16
7865	a1	13	LOADING	16	37.462
7866	a1	13	BUSY	37.462	271.689
7867	a1	13	UNLOADING	271.689	315.448
7868	a1	13	TRANSPORTING	315.448	317.507
7869	a1	13	IDLE	317.507	547.819
7870	a1	13	LOADING	547.819	568.132
7871	a1	13	BUSY	568.132	826.696
7872	a1	13	UNLOADING	826.696	869.672
7873	a1	13	TRANSPORTING	869.672	871.713
7874	a1	13	IDLE	871.713	2445.317
7875	b1	13	IDLE	0	40
7876	b1	13	LOADING	40	61.462
7877	b1	13	BUSY	61.462	295.689
7878	b1	13	UNLOADING	295.689	339.448
7879	b1	13	TRANSPORTING	339.448	341.507
7880	b1	13	IDLE	341.507	642.63
7881	b1	13	LOADING	642.63	662.943
7882	b1	13	BUSY	662.943	921.507
7883	b1	13	UNLOADING	921.507	964.483
7884	b1	13	TRANSPORTING	964.483	966.524
7885	b1	13	IDLE	966.524	2445.317
7886	c1	13	IDLE	0	317.507
7887	c1	13	LOADING	317.507	333.603
7888	c1	13	BUSY	333.603	364.833
7889	c1	13	UNLOADING	364.833	380.145
7890	c1	13	TRANSPORTING	380.145	382.212
7891	c1	13	IDLE	382.212	482.715
7892	c1	13	LOADING	482.715	499.167
7893	c1	13	BUSY	499.167	529.185
7894	c1	13	UNLOADING	529.185	545.631
7895	c1	13	TRANSPORTING	545.631	547.819
7896	c1	13	IDLE	547.819	575.732
7897	c1	13	LOADING	575.732	592.153
7898	c1	13	BUSY	592.153	624.964
7899	c1	13	UNLOADING	624.964	640.56
7900	c1	13	TRANSPORTING	640.56	642.63
7901	c1	13	IDLE	642.63	2445.317
7902	d1	13	IDLE	0	341.507
7903	d1	13	LOADING	341.507	357.603
7904	d1	13	BUSY	357.603	388.833
7905	d1	13	UNLOADING	388.833	404.145
7906	d1	13	TRANSPORTING	404.145	406.212
7907	d1	13	IDLE	406.212	2445.317
7908	e1	13	IDLE	0	382.212
7909	e1	13	SETUP	382.212	394.704
7910	e1	13	LOADING	394.704	404.911
7911	e1	13	BUSY	404.911	461.741
7912	e1	13	UNLOADING	461.741	472.709
7913	e1	13	TRANSPORTING	472.709	482.715
7914	e1	13	LOADING	482.715	493.679
7915	e1	13	BUSY	493.679	553.848
7916	e1	13	UNLOADING	553.848	564.795
7917	e1	13	TRANSPORTING	564.795	575.732
7918	e1	13	IDLE	575.732	871.713
7919	e1	13	SETUP	871.713	882.061
7920	e1	13	LOADING	882.061	892.355
7921	e1	13	BUSY	892.355	902.861
7922	e1	13	UNLOADING	902.861	912.977
7923	e1	13	TRANSPORTING	912.977	923.748
7924	e1	13	IDLE	923.748	966.524
7925	e1	13	LOADING	966.524	977.184
7926	e1	13	BUSY	977.184	987.341
7927	e1	13	UNLOADING	987.341	997.719
7928	e1	13	TRANSPORTING	997.719	1007.859
7929	e1	13	IDLE	1007.859	2445.317
7930	f1	13	IDLE	0	382.212
7931	f1	13	SETUP	382.212	394.704
7932	f1	13	LOADING	394.704	404.911
7933	f1	13	BUSY	404.911	461.741
7934	f1	13	UNLOADING	461.741	472.709
7935	f1	13	TRANSPORTING	472.709	482.715
7936	f1	13	LOADING	482.715	493.679
7937	f1	13	BUSY	493.679	553.848
7938	f1	13	UNLOADING	553.848	564.795
7939	f1	13	TRANSPORTING	564.795	575.732
7940	f1	13	IDLE	575.732	871.713
7941	f1	13	SETUP	871.713	882.061
7942	f1	13	LOADING	882.061	892.355
7943	f1	13	BUSY	892.355	902.861
7944	f1	13	UNLOADING	902.861	912.977
7945	f1	13	TRANSPORTING	912.977	923.748
7946	f1	13	IDLE	923.748	966.524
7947	f1	13	LOADING	966.524	977.184
7948	f1	13	BUSY	977.184	987.341
7949	f1	13	UNLOADING	987.341	997.719
7950	f1	13	TRANSPORTING	997.719	1007.859
7951	f1	13	IDLE	1007.859	2445.317
7952	g1	13	IDLE	0	382.212
7953	g1	13	SETUP	382.212	394.704
7954	g1	13	LOADING	394.704	404.911
7955	g1	13	BUSY	404.911	461.741
7956	g1	13	UNLOADING	461.741	472.709
7957	g1	13	TRANSPORTING	472.709	482.715
7958	g1	13	LOADING	482.715	493.679
7959	g1	13	BUSY	493.679	553.848
7960	g1	13	UNLOADING	553.848	564.795
7961	g1	13	TRANSPORTING	564.795	575.732
7962	g1	13	IDLE	575.732	871.713
7963	g1	13	SETUP	871.713	882.061
7964	g1	13	LOADING	882.061	892.355
7965	g1	13	BUSY	892.355	902.861
7966	g1	13	UNLOADING	902.861	912.977
7967	g1	13	TRANSPORTING	912.977	923.748
7968	g1	13	IDLE	923.748	966.524
7969	g1	13	LOADING	966.524	977.184
7970	g1	13	BUSY	977.184	987.341
7971	g1	13	UNLOADING	987.341	997.719
7972	g1	13	TRANSPORTING	997.719	1007.859
7973	g1	13	IDLE	1007.859	2445.317
7974	a2	13	IDLE	0	923.748
7975	a2	13	LOADING	923.748	945.209
7976	a2	13	BUSY	945.209	1179.436
7977	a2	13	UNLOADING	1179.436	1223.196
7978	a2	13	TRANSPORTING	1223.196	1225.254
7979	a2	13	IDLE	1225.254	1663.794
7980	a2	13	LOADING	1663.794	1684.108
7981	a2	13	BUSY	1684.108	1942.672
7982	a2	13	UNLOADING	1942.672	1985.648
7983	a2	13	TRANSPORTING	1985.648	1987.689
7984	a2	13	IDLE	1987.689	2445.317
7985	b2	13	IDLE	0	1007.859
7986	b2	13	LOADING	1007.859	1029.32
7987	b2	13	BUSY	1029.32	1263.547
7988	b2	13	UNLOADING	1263.547	1307.307
7989	b2	13	TRANSPORTING	1307.307	1309.366
7990	b2	13	IDLE	1309.366	1965.048
7991	b2	13	LOADING	1965.048	1985.362
7992	b2	13	BUSY	1985.362	2243.926
7993	b2	13	UNLOADING	2243.926	2286.902
7994	b2	13	TRANSPORTING	2286.902	2288.943
7995	b2	13	IDLE	2288.943	2445.317
7996	c2	13	IDLE	0	1225.254
7997	c2	13	LOADING	1225.254	1241.351
7998	c2	13	BUSY	1241.351	1272.581
7999	c2	13	UNLOADING	1272.581	1287.893
8000	c2	13	TRANSPORTING	1287.893	1289.959
8001	c2	13	IDLE	1289.959	1309.366
8002	c2	13	LOADING	1309.366	1325.817
8003	c2	13	BUSY	1325.817	1355.835
8004	c2	13	UNLOADING	1355.835	1372.281
8005	c2	13	TRANSPORTING	1372.281	1374.469
8006	c2	13	IDLE	1374.469	1596.897
8007	c2	13	LOADING	1596.897	1613.318
8008	c2	13	BUSY	1613.318	1646.129
8009	c2	13	UNLOADING	1646.129	1661.725
8010	c2	13	TRANSPORTING	1661.725	1663.794
8011	c2	13	IDLE	1663.794	1900.76
8012	c2	13	LOADING	1900.76	1916.201
8013	c2	13	BUSY	1916.201	1947.72
8014	c2	13	UNLOADING	1947.72	1962.894
8015	c2	13	TRANSPORTING	1962.894	1965.048
8016	c2	13	IDLE	1965.048	2445.317
8017	d2	13	IDLE	0	2445.317
8018	e2	13	IDLE	0	1289.959
8019	e2	13	SETUP	1289.959	1302.451
8020	e2	13	LOADING	1302.451	1312.659
8021	e2	13	BUSY	1312.659	1369.489
8022	e2	13	UNLOADING	1369.489	1380.457
8023	e2	13	TRANSPORTING	1380.457	1390.463
8024	e2	13	SETUP	1390.463	1402.955
8025	e2	13	LOADING	1402.955	1413.895
8026	e2	13	BUSY	1413.895	1474.104
8027	e2	13	UNLOADING	1474.104	1485.041
8028	e2	13	TRANSPORTING	1485.041	1495.439
8029	e2	13	SETUP	1495.439	1507.931
8030	e2	13	LOADING	1507.931	1518.225
8031	e2	13	BUSY	1518.225	1576.01
8032	e2	13	UNLOADING	1576.01	1586.126
8033	e2	13	TRANSPORTING	1586.126	1596.897
8034	e2	13	SETUP	1596.897	1609.389
8035	e2	13	LOADING	1609.389	1619.546
8036	e2	13	BUSY	1619.546	1676.626
8037	e2	13	UNLOADING	1676.626	1686.766
8038	e2	13	TRANSPORTING	1686.766	1697.461
8039	e2	13	SETUP	1697.461	1709.953
8040	e2	13	LOADING	1709.953	1719.958
8041	e2	13	BUSY	1719.958	1777.835
8042	e2	13	UNLOADING	1777.835	1788.579
8043	e2	13	TRANSPORTING	1788.579	1798.721
8044	e2	13	SETUP	1798.721	1811.213
8045	e2	13	LOADING	1811.213	1821.758
8046	e2	13	BUSY	1821.758	1879.932
8047	e2	13	UNLOADING	1879.932	1890.137
8048	e2	13	TRANSPORTING	1890.137	1900.76
8049	e2	13	IDLE	1900.76	1987.689
8050	e2	13	SETUP	1987.689	1997.699
8051	e2	13	LOADING	1997.699	2007.86
8052	e2	13	BUSY	2007.86	2018.038
8053	e2	13	UNLOADING	2018.038	2028.579
8054	e2	13	TRANSPORTING	2028.579	2039.553
8055	e2	13	SETUP	2039.553	2049.563
8056	e2	13	LOADING	2049.563	2059.958
8057	e2	13	BUSY	2059.958	2070.175
8058	e2	13	UNLOADING	2070.175	2080.607
8059	e2	13	TRANSPORTING	2080.607	2090.841
8060	e2	13	SETUP	2090.841	2100.851
8061	e2	13	LOADING	2100.851	2110.89
8062	e2	13	BUSY	2110.89	2121.482
8063	e2	13	UNLOADING	2121.482	2132.137
8064	e2	13	TRANSPORTING	2132.137	2142.257
8065	e2	13	IDLE	2142.257	2288.943
8066	e2	13	SETUP	2288.943	2298.954
8067	e2	13	LOADING	2298.954	2309.938
8068	e2	13	BUSY	2309.938	2320.145
8069	e2	13	UNLOADING	2320.145	2330.519
8070	e2	13	TRANSPORTING	2330.519	2340.983
8071	e2	13	SETUP	2340.983	2350.993
8072	e2	13	LOADING	2350.993	2361.436
8073	e2	13	BUSY	2361.436	2371.941
8074	e2	13	UNLOADING	2371.941	2382.94
8075	e2	13	TRANSPORTING	2382.94	2393.57
8076	e2	13	SETUP	2393.57	2403.581
8077	e2	13	LOADING	2403.581	2414.088
8078	e2	13	BUSY	2414.088	2424.58
8079	e2	13	UNLOADING	2424.58	2435.009
8080	e2	13	TRANSPORTING	2435.009	2445.317
8081	a1	14	IDLE	0	8
8082	a1	14	LOADING	8	29.462
8083	a1	14	BUSY	29.462	263.689
8084	a1	14	UNLOADING	263.689	307.448
8085	a1	14	TRANSPORTING	307.448	309.507
8086	a1	14	LOADING	309.507	329.82
8087	a1	14	BUSY	329.82	563.33
8088	a1	14	UNLOADING	563.33	606.306
8089	a1	14	TRANSPORTING	606.306	608.347
8090	a1	14	LOADING	608.347	628.703
8091	a1	14	BUSY	628.703	865.862
8092	a1	14	UNLOADING	865.862	906.794
8093	a1	14	TRANSPORTING	906.794	908.818
8094	a1	14	LOADING	908.818	929.745
8095	a1	14	BUSY	929.745	1196.047
8096	a1	14	UNLOADING	1196.047	1238.078
8097	a1	14	TRANSPORTING	1238.078	1240.27
8098	a1	14	LOADING	1240.27	1261.446
8099	a1	14	BUSY	1261.446	1534.27
8100	a1	14	UNLOADING	1534.27	1578.203
8101	a1	14	TRANSPORTING	1578.203	1580.205
8102	a1	14	LOADING	1580.205	1601.651
8103	a1	14	BUSY	1601.651	1881.822
8104	a1	14	UNLOADING	1881.822	1924.29
8105	a1	14	TRANSPORTING	1924.29	1926.409
8106	a1	14	IDLE	1926.409	4617.849
8107	b1	14	IDLE	0	24
8108	b1	14	LOADING	24	45.462
8109	b1	14	BUSY	45.462	279.689
8110	b1	14	UNLOADING	279.689	323.448
8111	b1	14	TRANSPORTING	323.448	325.507
8112	b1	14	LOADING	325.507	345.82
8113	b1	14	BUSY	345.82	579.33
8114	b1	14	UNLOADING	579.33	622.306
8115	b1	14	TRANSPORTING	622.306	624.347
8116	b1	14	LOADING	624.347	644.703
8117	b1	14	BUSY	644.703	881.862
8118	b1	14	UNLOADING	881.862	922.794
8119	b1	14	TRANSPORTING	922.794	924.818
8120	b1	14	LOADING	924.818	945.745
8121	b1	14	BUSY	945.745	1212.047
8122	b1	14	UNLOADING	1212.047	1254.078
8123	b1	14	TRANSPORTING	1254.078	1256.27
8124	b1	14	LOADING	1256.27	1277.446
8125	b1	14	BUSY	1277.446	1550.27
8126	b1	14	UNLOADING	1550.27	1594.203
8127	b1	14	TRANSPORTING	1594.203	1596.205
8128	b1	14	LOADING	1596.205	1617.651
8129	b1	14	BUSY	1617.651	1897.822
8130	b1	14	UNLOADING	1897.822	1940.29
8131	b1	14	TRANSPORTING	1940.29	1942.409
8132	b1	14	IDLE	1942.409	4617.849
8133	c1	14	IDLE	0	309.507
8134	c1	14	LOADING	309.507	325.603
8135	c1	14	BUSY	325.603	356.833
8136	c1	14	UNLOADING	356.833	372.145
8137	c1	14	TRANSPORTING	372.145	374.212
8138	c1	14	IDLE	374.212	474.715
8139	c1	14	LOADING	474.715	491.167
8140	c1	14	BUSY	491.167	521.185
8141	c1	14	UNLOADING	521.185	537.631
8142	c1	14	TRANSPORTING	537.631	539.819
8143	c1	14	IDLE	539.819	572.031
8144	c1	14	LOADING	572.031	588.452
8145	c1	14	BUSY	588.452	621.263
8146	c1	14	UNLOADING	621.263	636.859
8147	c1	14	TRANSPORTING	636.859	638.928
8148	c1	14	LOADING	638.928	654.369
8149	c1	14	BUSY	654.369	685.889
8150	c1	14	UNLOADING	685.889	701.063
8151	c1	14	TRANSPORTING	701.063	703.217
8152	c1	14	IDLE	703.217	767.59
8153	c1	14	LOADING	767.59	783.58
8154	c1	14	BUSY	783.58	814.05
8155	c1	14	UNLOADING	814.05	829.618
8156	c1	14	TRANSPORTING	829.618	831.646
8157	c1	14	IDLE	831.646	855.142
8158	c1	14	LOADING	855.142	871.184
8159	c1	14	BUSY	871.184	903.6
8160	c1	14	UNLOADING	903.6	918.608
8161	c1	14	TRANSPORTING	918.608	920.712
8162	c1	14	IDLE	920.712	924.818
8163	c1	14	LOADING	924.818	940.934
8164	c1	14	BUSY	940.934	971.36
8165	c1	14	UNLOADING	971.36	987.083
8166	c1	14	TRANSPORTING	987.083	989.192
8167	c1	14	IDLE	989.192	1068.529
8168	c1	14	LOADING	1068.529	1084.394
8169	c1	14	BUSY	1084.394	1115.009
8170	c1	14	UNLOADING	1115.009	1130.944
8171	c1	14	TRANSPORTING	1130.944	1132.981
8172	c1	14	IDLE	1132.981	1156.041
8173	c1	14	LOADING	1156.041	1171.057
8174	c1	14	BUSY	1171.057	1201.54
8175	c1	14	UNLOADING	1201.54	1216.807
8176	c1	14	TRANSPORTING	1216.807	1218.915
8177	c1	14	IDLE	1218.915	4617.849
8178	d1	14	IDLE	0	325.507
8179	d1	14	LOADING	325.507	341.603
8180	d1	14	BUSY	341.603	372.833
8181	d1	14	UNLOADING	372.833	388.145
8182	d1	14	TRANSPORTING	388.145	390.212
8183	d1	14	IDLE	390.212	608.347
8184	d1	14	LOADING	608.347	624.798
8185	d1	14	BUSY	624.798	654.817
8186	d1	14	UNLOADING	654.817	671.262
8187	d1	14	TRANSPORTING	671.262	673.45
8188	d1	14	IDLE	673.45	908.818
8189	d1	14	LOADING	908.818	925.239
8190	d1	14	BUSY	925.239	958.05
8191	d1	14	UNLOADING	958.05	973.646
8192	d1	14	TRANSPORTING	973.646	975.716
8193	d1	14	IDLE	975.716	4617.849
8194	e1	14	IDLE	0	374.212
8195	e1	14	SETUP	374.212	386.704
8196	e1	14	LOADING	386.704	396.911
8197	e1	14	BUSY	396.911	453.741
8198	e1	14	UNLOADING	453.741	464.709
8199	e1	14	TRANSPORTING	464.709	474.715
8200	e1	14	SETUP	474.715	480.185
8201	e1	14	LOADING	480.185	491.132
8202	e1	14	BUSY	491.132	551.286
8203	e1	14	UNLOADING	551.286	561.683
8204	e1	14	TRANSPORTING	561.683	572.031
8205	e1	14	IDLE	572.031	673.45
8206	e1	14	LOADING	673.45	683.744
8207	e1	14	BUSY	683.744	741.53
8208	e1	14	UNLOADING	741.53	751.646
8209	e1	14	TRANSPORTING	751.646	762.417
8210	e1	14	SETUP	762.417	767.495
8211	e1	14	LOADING	767.495	777.873
8212	e1	14	BUSY	777.873	833.642
8213	e1	14	UNLOADING	833.642	844.337
8214	e1	14	TRANSPORTING	844.337	855.142
8215	e1	14	IDLE	855.142	975.716
8216	e1	14	SETUP	975.716	980.977
8217	e1	14	LOADING	980.977	991.721
8218	e1	14	BUSY	991.721	1047.502
8219	e1	14	UNLOADING	1047.502	1057.984
8220	e1	14	TRANSPORTING	1057.984	1068.529
8221	e1	14	LOADING	1068.529	1079.106
8222	e1	14	BUSY	1079.106	1135.233
8223	e1	14	UNLOADING	1135.233	1145.856
8224	e1	14	TRANSPORTING	1145.856	1156.041
8225	e1	14	IDLE	1156.041	1240.27
8226	e1	14	SETUP	1240.27	1252.463
8227	e1	14	LOADING	1252.463	1262.641
8228	e1	14	BUSY	1262.641	1273.182
8229	e1	14	UNLOADING	1273.182	1284.156
8230	e1	14	TRANSPORTING	1284.156	1294.401
8231	e1	14	SETUP	1294.401	1299.51
8232	e1	14	LOADING	1299.51	1309.942
8233	e1	14	BUSY	1309.942	1320.175
8234	e1	14	UNLOADING	1320.175	1331.065
8235	e1	14	TRANSPORTING	1331.065	1341.103
8236	e1	14	IDLE	1341.103	1580.205
8237	e1	14	SETUP	1580.205	1585.532
8238	e1	14	LOADING	1585.532	1595.652
8239	e1	14	BUSY	1595.652	1606.305
8240	e1	14	UNLOADING	1606.305	1617.289
8241	e1	14	TRANSPORTING	1617.289	1627.496
8242	e1	14	SETUP	1627.496	1632.727
8243	e1	14	LOADING	1632.727	1643.061
8244	e1	14	BUSY	1643.061	1653.504
8245	e1	14	UNLOADING	1653.504	1664.008
8246	e1	14	TRANSPORTING	1664.008	1675.007
8247	e1	14	IDLE	1675.007	1926.409
8248	e1	14	LOADING	1926.409	1937.039
8249	e1	14	BUSY	1937.039	1947.949
8250	e1	14	UNLOADING	1947.949	1958.456
8251	e1	14	TRANSPORTING	1958.456	1968.948
8252	e1	14	LOADING	1968.948	1979.376
8253	e1	14	BUSY	1979.376	1989.685
8254	e1	14	UNLOADING	1989.685	2000.402
8255	e1	14	TRANSPORTING	2000.402	2011.364
8256	e1	14	IDLE	2011.364	4617.849
8257	f1	14	IDLE	0	374.212
8258	f1	14	SETUP	374.212	386.704
8259	f1	14	LOADING	386.704	396.911
8260	f1	14	BUSY	396.911	453.741
8261	f1	14	UNLOADING	453.741	464.709
8262	f1	14	TRANSPORTING	464.709	474.715
8263	f1	14	SETUP	474.715	480.185
8264	f1	14	LOADING	480.185	491.132
8265	f1	14	BUSY	491.132	551.286
8266	f1	14	UNLOADING	551.286	561.683
8267	f1	14	TRANSPORTING	561.683	572.031
8268	f1	14	IDLE	572.031	673.45
8269	f1	14	LOADING	673.45	683.744
8270	f1	14	BUSY	683.744	741.53
8271	f1	14	UNLOADING	741.53	751.646
8272	f1	14	TRANSPORTING	751.646	762.417
8273	f1	14	SETUP	762.417	767.495
8274	f1	14	LOADING	767.495	777.873
8275	f1	14	BUSY	777.873	833.642
8276	f1	14	UNLOADING	833.642	844.337
8277	f1	14	TRANSPORTING	844.337	855.142
8278	f1	14	IDLE	855.142	975.716
8279	f1	14	LOADING	975.716	985.721
8280	f1	14	BUSY	985.721	1043.598
8281	f1	14	UNLOADING	1043.598	1054.342
8282	f1	14	TRANSPORTING	1054.342	1064.484
8283	f1	14	LOADING	1064.484	1074.966
8284	f1	14	BUSY	1074.966	1132.961
8285	f1	14	UNLOADING	1132.961	1143.538
8286	f1	14	TRANSPORTING	1143.538	1153.743
8287	f1	14	IDLE	1153.743	1240.27
8288	f1	14	SETUP	1240.27	1252.492
8289	f1	14	LOADING	1252.492	1262.503
8290	f1	14	BUSY	1262.503	1272.664
8291	f1	14	UNLOADING	1272.664	1282.842
8292	f1	14	TRANSPORTING	1282.842	1293.382
8293	f1	14	SETUP	1293.382	1298.505
8294	f1	14	LOADING	1298.505	1308.899
8295	f1	14	BUSY	1308.899	1319.117
8296	f1	14	UNLOADING	1319.117	1329.549
8297	f1	14	TRANSPORTING	1329.549	1339.782
8298	f1	14	IDLE	1339.782	1580.205
8299	f1	14	SETUP	1580.205	1585.224
8300	f1	14	LOADING	1585.224	1595.816
8301	f1	14	BUSY	1595.816	1606.471
8302	f1	14	UNLOADING	1606.471	1616.591
8303	f1	14	TRANSPORTING	1616.591	1627.244
8304	f1	14	SETUP	1627.244	1632.347
8305	f1	14	LOADING	1632.347	1642.722
8306	f1	14	BUSY	1642.722	1653.185
8307	f1	14	UNLOADING	1653.185	1663.519
8308	f1	14	TRANSPORTING	1663.519	1673.962
8309	f1	14	IDLE	1673.962	1926.409
8310	f1	14	LOADING	1926.409	1936.913
8311	f1	14	BUSY	1936.913	1947.912
8312	f1	14	UNLOADING	1947.912	1958.542
8313	f1	14	TRANSPORTING	1958.542	1969.452
8314	f1	14	LOADING	1969.452	1979.959
8315	f1	14	BUSY	1979.959	1990.451
8316	f1	14	UNLOADING	1990.451	2000.88
8317	f1	14	TRANSPORTING	2000.88	2011.188
8318	f1	14	IDLE	2011.188	4617.849
8319	g1	14	IDLE	0	374.212
8320	g1	14	SETUP	374.212	386.704
8321	g1	14	LOADING	386.704	396.911
8322	g1	14	BUSY	396.911	453.741
8323	g1	14	UNLOADING	453.741	464.709
8324	g1	14	TRANSPORTING	464.709	474.715
8325	g1	14	LOADING	474.715	485.679
8326	g1	14	BUSY	485.679	545.848
8327	g1	14	UNLOADING	545.848	556.795
8328	g1	14	TRANSPORTING	556.795	567.732
8329	g1	14	IDLE	567.732	673.45
8330	g1	14	SETUP	673.45	678.624
8331	g1	14	LOADING	678.624	688.918
8332	g1	14	BUSY	688.918	746.704
8333	g1	14	UNLOADING	746.704	756.82
8334	g1	14	TRANSPORTING	756.82	767.59
8335	g1	14	LOADING	767.59	778.25
8336	g1	14	BUSY	778.25	834.112
8337	g1	14	UNLOADING	834.112	844.491
8338	g1	14	TRANSPORTING	844.491	854.63
8339	g1	14	IDLE	854.63	975.716
8340	g1	14	LOADING	975.716	986.411
8341	g1	14	BUSY	986.411	1045.839
8342	g1	14	UNLOADING	1045.839	1055.844
8343	g1	14	TRANSPORTING	1055.844	1066.368
8344	g1	14	LOADING	1066.368	1077.112
8345	g1	14	BUSY	1077.112	1132.893
8346	g1	14	UNLOADING	1132.893	1143.374
8347	g1	14	TRANSPORTING	1143.374	1153.919
8348	g1	14	IDLE	1153.919	1240.27
8349	g1	14	SETUP	1240.27	1252.516
8350	g1	14	LOADING	1252.516	1263.139
8351	g1	14	BUSY	1263.139	1273.324
8352	g1	14	UNLOADING	1273.324	1283.335
8353	g1	14	TRANSPORTING	1283.335	1293.496
8354	g1	14	SETUP	1293.496	1298.766
8355	g1	14	LOADING	1298.766	1309.74
8356	g1	14	BUSY	1309.74	1319.985
8357	g1	14	UNLOADING	1319.985	1330.38
8358	g1	14	TRANSPORTING	1330.38	1340.597
8359	g1	14	IDLE	1340.597	1580.205
8360	g1	14	SETUP	1580.205	1585.321
8361	g1	14	LOADING	1585.321	1596.211
8362	g1	14	BUSY	1596.211	1606.249
8363	g1	14	UNLOADING	1606.249	1616.842
8364	g1	14	TRANSPORTING	1616.842	1627.497
8365	g1	14	SETUP	1627.497	1632.823
8366	g1	14	LOADING	1632.823	1643.808
8367	g1	14	BUSY	1643.808	1654.014
8368	g1	14	UNLOADING	1654.014	1664.389
8369	g1	14	TRANSPORTING	1664.389	1674.852
8370	g1	14	IDLE	1674.852	1926.409
8371	g1	14	LOADING	1926.409	1936.742
8372	g1	14	BUSY	1936.742	1947.185
8373	g1	14	UNLOADING	1947.185	1957.69
8374	g1	14	TRANSPORTING	1957.69	1968.689
8375	g1	14	LOADING	1968.689	1979.319
8376	g1	14	BUSY	1979.319	1990.229
8377	g1	14	UNLOADING	1990.229	2000.736
8378	g1	14	TRANSPORTING	2000.736	2011.228
8379	g1	14	IDLE	2011.228	4617.849
8380	a2	14	IDLE	0	1294.401
8381	a2	14	LOADING	1294.401	1315.863
8382	a2	14	BUSY	1315.863	1550.09
8383	a2	14	UNLOADING	1550.09	1593.849
8384	a2	14	TRANSPORTING	1593.849	1595.908
8385	a2	14	IDLE	1595.908	1627.497
8386	a2	14	LOADING	1627.497	1647.811
8387	a2	14	BUSY	1647.811	1881.32
8388	a2	14	UNLOADING	1881.32	1924.296
8389	a2	14	TRANSPORTING	1924.296	1926.337
8390	a2	14	IDLE	1926.337	1969.452
8391	a2	14	LOADING	1969.452	1989.808
8392	a2	14	BUSY	1989.808	2226.967
8393	a2	14	UNLOADING	2226.967	2267.899
8394	a2	14	TRANSPORTING	2267.899	2269.923
8395	a2	14	LOADING	2269.923	2290.85
8396	a2	14	BUSY	2290.85	2557.152
8397	a2	14	UNLOADING	2557.152	2599.183
8398	a2	14	TRANSPORTING	2599.183	2601.375
8399	a2	14	LOADING	2601.375	2622.551
8400	a2	14	BUSY	2622.551	2895.375
8401	a2	14	UNLOADING	2895.375	2939.308
8402	a2	14	TRANSPORTING	2939.308	2941.31
8403	a2	14	IDLE	2941.31	3363.001
8404	a2	14	LOADING	3363.001	3384.448
8405	a2	14	BUSY	3384.448	3664.619
8406	a2	14	UNLOADING	3664.619	3707.087
8407	a2	14	TRANSPORTING	3707.087	3709.205
8408	a2	14	IDLE	3709.205	4130.309
8409	a2	14	LOADING	4130.309	4151.517
8410	a2	14	BUSY	4151.517	4415.539
8411	a2	14	UNLOADING	4415.539	4457.232
8412	a2	14	TRANSPORTING	4457.232	4459.241
8413	a2	14	IDLE	4459.241	4617.849
8414	b2	14	IDLE	0	1341.103
8415	b2	14	LOADING	1341.103	1362.565
8416	b2	14	BUSY	1362.565	1596.792
8417	b2	14	UNLOADING	1596.792	1640.551
8418	b2	14	TRANSPORTING	1640.551	1642.61
8419	b2	14	IDLE	1642.61	1675.007
8420	b2	14	LOADING	1675.007	1695.321
8421	b2	14	BUSY	1695.321	1928.83
8422	b2	14	UNLOADING	1928.83	1971.806
8423	b2	14	TRANSPORTING	1971.806	1973.847
8424	b2	14	IDLE	1973.847	2011.364
8425	b2	14	LOADING	2011.364	2031.72
8426	b2	14	BUSY	2031.72	2268.879
8427	b2	14	UNLOADING	2268.879	2309.812
8428	b2	14	TRANSPORTING	2309.812	2311.836
8429	b2	14	IDLE	2311.836	2312.472
8430	b2	14	LOADING	2312.472	2333.399
8431	b2	14	BUSY	2333.399	2599.701
8432	b2	14	UNLOADING	2599.701	2641.731
8433	b2	14	TRANSPORTING	2641.731	2643.924
8434	b2	14	IDLE	2643.924	3674.488
8435	b2	14	LOADING	3674.488	3695.664
8436	b2	14	BUSY	3695.664	3968.488
8437	b2	14	UNLOADING	3968.488	4012.421
8438	b2	14	TRANSPORTING	4012.421	4014.422
8439	b2	14	IDLE	4014.422	4617.849
8440	c2	14	IDLE	0	1595.908
8441	c2	14	LOADING	1595.908	1612.004
8442	c2	14	BUSY	1612.004	1643.235
8443	c2	14	UNLOADING	1643.235	1658.546
8444	c2	14	TRANSPORTING	1658.546	1660.613
8445	c2	14	IDLE	1660.613	1926.337
8446	c2	14	LOADING	1926.337	1942.789
8447	c2	14	BUSY	1942.789	1972.807
8448	c2	14	UNLOADING	1972.807	1989.253
8449	c2	14	TRANSPORTING	1989.253	1991.44
8450	c2	14	LOADING	1991.44	2007.861
8451	c2	14	BUSY	2007.861	2040.673
8452	c2	14	UNLOADING	2040.673	2056.268
8453	c2	14	TRANSPORTING	2056.268	2058.338
8454	c2	14	IDLE	2058.338	2248.184
8455	c2	14	LOADING	2248.184	2263.625
8456	c2	14	BUSY	2263.625	2295.144
8457	c2	14	UNLOADING	2295.144	2310.318
8458	c2	14	TRANSPORTING	2310.318	2312.472
8459	c2	14	LOADING	2312.472	2328.462
8460	c2	14	BUSY	2328.462	2358.932
8461	c2	14	UNLOADING	2358.932	2374.5
8462	c2	14	TRANSPORTING	2374.5	2376.528
8463	c2	14	IDLE	2376.528	2531.48
8464	c2	14	LOADING	2531.48	2547.522
8465	c2	14	BUSY	2547.522	2579.938
8466	c2	14	UNLOADING	2579.938	2594.945
8467	c2	14	TRANSPORTING	2594.945	2597.05
8468	c2	14	IDLE	2597.05	3298.628
8469	c2	14	LOADING	3298.628	3314.744
8470	c2	14	BUSY	3314.744	3345.17
8471	c2	14	UNLOADING	3345.17	3360.893
8472	c2	14	TRANSPORTING	3360.893	3363.001
8473	c2	14	IDLE	3363.001	3610.036
8474	c2	14	LOADING	3610.036	3625.901
8475	c2	14	BUSY	3625.901	3656.516
8476	c2	14	UNLOADING	3656.516	3672.451
8477	c2	14	TRANSPORTING	3672.451	3674.488
8478	c2	14	IDLE	3674.488	4067.434
8479	c2	14	LOADING	4067.434	4082.45
8480	c2	14	BUSY	4082.45	4112.934
8481	c2	14	UNLOADING	4112.934	4128.201
8482	c2	14	TRANSPORTING	4128.201	4130.309
8483	c2	14	IDLE	4130.309	4617.849
8484	d2	14	IDLE	0	1642.61
8485	d2	14	LOADING	1642.61	1658.707
8486	d2	14	BUSY	1658.707	1689.937
8487	d2	14	UNLOADING	1689.937	1705.248
8488	d2	14	TRANSPORTING	1705.248	1707.315
8489	d2	14	IDLE	1707.315	1967.55
8490	d2	14	LOADING	1967.55	1984.002
8491	d2	14	BUSY	1984.002	2014.02
8492	d2	14	UNLOADING	2014.02	2030.466
8493	d2	14	TRANSPORTING	2030.466	2032.654
8494	d2	14	IDLE	2032.654	2269.923
8495	d2	14	LOADING	2269.923	2286.344
8496	d2	14	BUSY	2286.344	2319.155
8497	d2	14	UNLOADING	2319.155	2334.751
8498	d2	14	TRANSPORTING	2334.751	2336.821
8499	d2	14	IDLE	2336.821	4617.849
8500	e2	14	IDLE	0	1660.613
8501	e2	14	SETUP	1660.613	1673.105
8502	e2	14	LOADING	1673.105	1683.312
8503	e2	14	BUSY	1683.312	1740.142
8504	e2	14	UNLOADING	1740.142	1751.11
8505	e2	14	TRANSPORTING	1751.11	1761.116
8506	e2	14	SETUP	1761.116	1773.608
8507	e2	14	LOADING	1773.608	1784.548
8508	e2	14	BUSY	1784.548	1844.758
8509	e2	14	UNLOADING	1844.758	1855.695
8510	e2	14	TRANSPORTING	1855.695	1866.092
8511	e2	14	SETUP	1866.092	1878.584
8512	e2	14	LOADING	1878.584	1888.878
8513	e2	14	BUSY	1888.878	1946.664
8514	e2	14	UNLOADING	1946.664	1956.78
8515	e2	14	TRANSPORTING	1956.78	1967.55
8516	e2	14	SETUP	1967.55	1972.629
8517	e2	14	LOADING	1972.629	1983.007
8518	e2	14	BUSY	1983.007	2038.776
8519	e2	14	UNLOADING	2038.776	2049.471
8520	e2	14	TRANSPORTING	2049.471	2060.276
8521	e2	14	SETUP	2060.276	2065.354
8522	e2	14	LOADING	2065.354	2075.877
8523	e2	14	BUSY	2075.877	2134.969
8524	e2	14	UNLOADING	2134.969	2145.111
8525	e2	14	TRANSPORTING	2145.111	2155.593
8526	e2	14	SETUP	2155.593	2160.671
8527	e2	14	LOADING	2160.671	2171.249
8528	e2	14	BUSY	2171.249	2227.376
8529	e2	14	UNLOADING	2227.376	2237.999
8530	e2	14	TRANSPORTING	2237.999	2248.184
8531	e2	14	SETUP	2248.184	2253.264
8532	e2	14	LOADING	2253.264	2263.442
8533	e2	14	BUSY	2263.442	2321.414
8534	e2	14	UNLOADING	2321.414	2332.388
8535	e2	14	TRANSPORTING	2332.388	2342.634
8536	e2	14	SETUP	2342.634	2347.714
8537	e2	14	LOADING	2347.714	2357.932
8538	e2	14	BUSY	2357.932	2415.308
8539	e2	14	UNLOADING	2415.308	2425.541
8540	e2	14	TRANSPORTING	2425.541	2436.431
8541	e2	14	SETUP	2436.431	2441.511
8542	e2	14	LOADING	2441.511	2452.104
8543	e2	14	BUSY	2452.104	2510.707
8544	e2	14	UNLOADING	2510.707	2520.827
8545	e2	14	TRANSPORTING	2520.827	2531.48
8546	e2	14	SETUP	2531.48	2536.583
8547	e2	14	LOADING	2536.583	2546.958
8548	e2	14	BUSY	2546.958	2604.506
8549	e2	14	UNLOADING	2604.506	2614.84
8550	e2	14	TRANSPORTING	2614.84	2625.283
8551	e2	14	SETUP	2625.283	2638.482
8552	e2	14	LOADING	2638.482	2649.112
8553	e2	14	BUSY	2649.112	2660.022
8554	e2	14	UNLOADING	2660.022	2670.529
8555	e2	14	TRANSPORTING	2670.529	2681.021
8556	e2	14	SETUP	2681.021	2694.219
8557	e2	14	LOADING	2694.219	2704.528
8558	e2	14	BUSY	2704.528	2715.245
8559	e2	14	UNLOADING	2715.245	2726.207
8560	e2	14	TRANSPORTING	2726.207	2736.417
8561	e2	14	SETUP	2736.417	2749.616
8562	e2	14	LOADING	2749.616	2760.164
8563	e2	14	BUSY	2760.164	2770.72
8564	e2	14	UNLOADING	2770.72	2781.308
8565	e2	14	TRANSPORTING	2781.308	2792.097
8566	e2	14	SETUP	2792.097	2797.199
8567	e2	14	LOADING	2797.199	2807.454
8568	e2	14	BUSY	2807.454	2818.232
8569	e2	14	UNLOADING	2818.232	2828.457
8570	e2	14	TRANSPORTING	2828.457	2839.44
8571	e2	14	SETUP	2839.44	2844.543
8572	e2	14	LOADING	2844.543	2855.379
8573	e2	14	BUSY	2855.379	2865.542
8574	e2	14	UNLOADING	2865.542	2876.179
8575	e2	14	TRANSPORTING	2876.179	2886.188
8576	e2	14	SETUP	2886.188	2891.291
8577	e2	14	LOADING	2891.291	2901.499
8578	e2	14	BUSY	2901.499	2912.379
8579	e2	14	UNLOADING	2912.379	2923.086
8580	e2	14	TRANSPORTING	2923.086	2933.809
8581	e2	14	SETUP	2933.809	2944.796
8582	e2	14	LOADING	2944.796	2954.95
8583	e2	14	BUSY	2954.95	3013.858
8584	e2	14	UNLOADING	3013.858	3024.682
8585	e2	14	TRANSPORTING	3024.682	3034.805
8586	e2	14	SETUP	3034.805	3047.384
8587	e2	14	LOADING	3047.384	3057.483
8588	e2	14	BUSY	3057.483	3068.101
8589	e2	14	UNLOADING	3068.101	3078.129
8590	e2	14	TRANSPORTING	3078.129	3088.72
8591	e2	14	SETUP	3088.72	3101.298
8592	e2	14	LOADING	3101.298	3111.372
8593	e2	14	BUSY	3111.372	3122.052
8594	e2	14	UNLOADING	3122.052	3132.332
8595	e2	14	TRANSPORTING	3132.332	3142.936
8596	e2	14	SETUP	3142.936	3155.515
8597	e2	14	LOADING	3155.515	3165.868
8598	e2	14	BUSY	3165.868	3176.467
8599	e2	14	UNLOADING	3176.467	3186.759
8600	e2	14	TRANSPORTING	3186.759	3197.636
8601	e2	14	SETUP	3197.636	3210.143
8602	e2	14	LOADING	3210.143	3220.519
8603	e2	14	BUSY	3220.519	3277.011
8604	e2	14	UNLOADING	3277.011	3287.741
8605	e2	14	TRANSPORTING	3287.741	3298.628
8606	e2	14	SETUP	3298.628	3311.136
8607	e2	14	LOADING	3311.136	3321.594
8608	e2	14	BUSY	3321.594	3381.337
8609	e2	14	UNLOADING	3381.337	3392.239
8610	e2	14	TRANSPORTING	3392.239	3402.301
8611	e2	14	SETUP	3402.301	3414.809
8612	e2	14	LOADING	3414.809	3425.237
8613	e2	14	BUSY	3425.237	3485.732
8614	e2	14	UNLOADING	3485.732	3495.794
8615	e2	14	TRANSPORTING	3495.794	3506.381
8616	e2	14	SETUP	3506.381	3518.889
8617	e2	14	LOADING	3518.889	3529.551
8618	e2	14	BUSY	3529.551	3589.541
8619	e2	14	UNLOADING	3589.541	3599.787
8620	e2	14	TRANSPORTING	3599.787	3610.036
8621	e2	14	SETUP	3610.036	3622.544
8622	e2	14	LOADING	3622.544	3632.881
8623	e2	14	BUSY	3632.881	3691.222
8624	e2	14	UNLOADING	3691.222	3701.537
8625	e2	14	TRANSPORTING	3701.537	3711.561
8626	e2	14	SETUP	3711.561	3721.931
8627	e2	14	LOADING	3721.931	3732.394
8628	e2	14	BUSY	3732.394	3742.572
8629	e2	14	UNLOADING	3742.572	3753.248
8630	e2	14	TRANSPORTING	3753.248	3763.963
8631	e2	14	SETUP	3763.963	3774.333
8632	e2	14	LOADING	3774.333	3785.262
8633	e2	14	BUSY	3785.262	3795.852
8634	e2	14	UNLOADING	3795.852	3806.496
8635	e2	14	TRANSPORTING	3806.496	3816.606
8636	e2	14	SETUP	3816.606	3826.975
8637	e2	14	LOADING	3826.975	3837.282
8638	e2	14	BUSY	3837.282	3848.162
8639	e2	14	UNLOADING	3848.162	3858.793
8640	e2	14	TRANSPORTING	3858.793	3869.722
8641	e2	14	SETUP	3869.722	3880.476
8642	e2	14	LOADING	3880.476	3890.634
8643	e2	14	BUSY	3890.634	3945.866
8644	e2	14	UNLOADING	3945.866	3956.244
8645	e2	14	TRANSPORTING	3956.244	3967.031
8646	e2	14	SETUP	3967.031	3977.786
8647	e2	14	LOADING	3977.786	3987.896
8648	e2	14	BUSY	3987.896	4047.088
8649	e2	14	UNLOADING	4047.088	4057.118
8650	e2	14	TRANSPORTING	4057.118	4067.434
8651	e2	14	SETUP	4067.434	4077.861
8652	e2	14	LOADING	4077.861	4088.261
8653	e2	14	BUSY	4088.261	4099.005
8654	e2	14	UNLOADING	4099.005	4109.37
8655	e2	14	TRANSPORTING	4109.37	4120.134
8656	e2	14	SETUP	4120.134	4130.561
8657	e2	14	LOADING	4130.561	4141.073
8658	e2	14	BUSY	4141.073	4151.552
8659	e2	14	UNLOADING	4151.552	4161.683
8660	e2	14	TRANSPORTING	4161.683	4171.715
8661	e2	14	SETUP	4171.715	4182.141
8662	e2	14	LOADING	4182.141	4192.833
8663	e2	14	BUSY	4192.833	4203.552
8664	e2	14	UNLOADING	4203.552	4214.33
8665	e2	14	TRANSPORTING	4214.33	4224.618
8666	e2	14	IDLE	4224.618	4459.241
8667	e2	14	SETUP	4459.241	4469.667
8668	e2	14	LOADING	4469.667	4480.634
8669	e2	14	BUSY	4480.634	4491.63
8670	e2	14	UNLOADING	4491.63	4501.869
8671	e2	14	TRANSPORTING	4501.869	4512.314
8672	e2	14	SETUP	4512.314	4522.741
8673	e2	14	LOADING	4522.741	4532.975
8674	e2	14	BUSY	4532.975	4543.631
8675	e2	14	UNLOADING	4543.631	4554.204
8676	e2	14	TRANSPORTING	4554.204	4564.76
8677	e2	14	SETUP	4564.76	4575.186
8678	e2	14	LOADING	4575.186	4586.106
8679	e2	14	BUSY	4586.106	4596.83
8680	e2	14	UNLOADING	4596.83	4607.607
8681	e2	14	TRANSPORTING	4607.607	4617.849
8682	a1	15	IDLE	0	8
8683	a1	15	LOADING	8	29.462
8684	a1	15	BUSY	29.462	263.689
8685	a1	15	UNLOADING	263.689	307.448
8686	a1	15	TRANSPORTING	307.448	309.507
8687	a1	15	LOADING	309.507	329.82
8688	a1	15	BUSY	329.82	563.33
8689	a1	15	UNLOADING	563.33	606.306
8690	a1	15	TRANSPORTING	606.306	608.347
8691	a1	15	IDLE	608.347	638.928
8692	a1	15	LOADING	638.928	659.284
8693	a1	15	BUSY	659.284	939.117
8694	a1	15	UNLOADING	939.117	980.05
8695	a1	15	TRANSPORTING	980.05	982.074
8696	a1	15	LOADING	982.074	1003
8697	a1	15	BUSY	1003	1269.302
8698	a1	15	UNLOADING	1269.302	1311.333
8699	a1	15	TRANSPORTING	1311.333	1313.525
8700	a1	15	IDLE	1313.525	3452.176
8701	b1	15	IDLE	0	24
8702	b1	15	LOADING	24	45.462
8703	b1	15	BUSY	45.462	279.689
8704	b1	15	UNLOADING	279.689	323.448
8705	b1	15	TRANSPORTING	323.448	325.507
8706	b1	15	LOADING	325.507	345.82
8707	b1	15	BUSY	345.82	579.33
8708	b1	15	UNLOADING	579.33	622.306
8709	b1	15	TRANSPORTING	622.306	624.347
8710	b1	15	IDLE	624.347	638.928
8711	b1	15	LOADING	638.928	659.284
8712	b1	15	BUSY	659.284	939.117
8713	b1	15	UNLOADING	939.117	980.05
8714	b1	15	TRANSPORTING	980.05	982.074
8715	b1	15	LOADING	982.074	1003
8716	b1	15	BUSY	1003	1269.302
8717	b1	15	UNLOADING	1269.302	1311.333
8718	b1	15	TRANSPORTING	1311.333	1313.525
8719	b1	15	IDLE	1313.525	3452.176
8720	c1	15	IDLE	0	309.507
8721	c1	15	LOADING	309.507	325.603
8722	c1	15	BUSY	325.603	356.833
8723	c1	15	UNLOADING	356.833	372.145
8724	c1	15	TRANSPORTING	372.145	374.212
8725	c1	15	IDLE	374.212	474.715
8726	c1	15	LOADING	474.715	491.167
8727	c1	15	BUSY	491.167	521.185
8728	c1	15	UNLOADING	521.185	537.631
8729	c1	15	TRANSPORTING	537.631	539.819
8730	c1	15	IDLE	539.819	572.031
8731	c1	15	LOADING	572.031	588.452
8732	c1	15	BUSY	588.452	621.263
8733	c1	15	UNLOADING	621.263	636.859
8734	c1	15	TRANSPORTING	636.859	638.928
8735	c1	15	LOADING	638.928	654.369
8736	c1	15	BUSY	654.369	685.889
8737	c1	15	UNLOADING	685.889	701.063
8738	c1	15	TRANSPORTING	701.063	703.217
8739	c1	15	IDLE	703.217	767.59
8740	c1	15	LOADING	767.59	783.58
8741	c1	15	BUSY	783.58	814.05
8742	c1	15	UNLOADING	814.05	829.618
8743	c1	15	TRANSPORTING	829.618	831.646
8744	c1	15	IDLE	831.646	860.316
8745	c1	15	LOADING	860.316	876.358
8746	c1	15	BUSY	876.358	908.774
8747	c1	15	UNLOADING	908.774	923.781
8748	c1	15	TRANSPORTING	923.781	925.886
8749	c1	15	IDLE	925.886	3452.176
8750	d1	15	IDLE	0	325.507
8751	d1	15	LOADING	325.507	341.603
8752	d1	15	BUSY	341.603	372.833
8753	d1	15	UNLOADING	372.833	388.145
8754	d1	15	TRANSPORTING	388.145	390.212
8755	d1	15	IDLE	390.212	608.347
8756	d1	15	LOADING	608.347	624.798
8757	d1	15	BUSY	624.798	654.817
8758	d1	15	UNLOADING	654.817	671.262
8759	d1	15	TRANSPORTING	671.262	673.45
8760	d1	15	IDLE	673.45	3452.176
8761	e1	15	IDLE	0	374.212
8762	e1	15	SETUP	374.212	386.704
8763	e1	15	LOADING	386.704	396.911
8764	e1	15	BUSY	396.911	453.741
8765	e1	15	UNLOADING	453.741	464.709
8766	e1	15	TRANSPORTING	464.709	474.715
8767	e1	15	LOADING	474.715	485.679
8768	e1	15	BUSY	485.679	545.848
8769	e1	15	UNLOADING	545.848	556.795
8770	e1	15	TRANSPORTING	556.795	567.732
8771	e1	15	IDLE	567.732	673.45
8772	e1	15	SETUP	673.45	678.624
8773	e1	15	LOADING	678.624	688.918
8774	e1	15	BUSY	688.918	746.704
8775	e1	15	UNLOADING	746.704	756.82
8776	e1	15	TRANSPORTING	756.82	767.59
8777	e1	15	SETUP	767.59	772.669
8778	e1	15	LOADING	772.669	783.047
8779	e1	15	BUSY	783.047	838.816
8780	e1	15	UNLOADING	838.816	849.511
8781	e1	15	TRANSPORTING	849.511	860.316
8782	e1	15	IDLE	860.316	982.074
8783	e1	15	SETUP	982.074	994.701
8784	e1	15	LOADING	994.701	1005.445
8785	e1	15	BUSY	1005.445	1015.587
8786	e1	15	UNLOADING	1015.587	1026.069
8787	e1	15	TRANSPORTING	1026.069	1036.614
8788	e1	15	SETUP	1036.614	1041.716
8789	e1	15	LOADING	1041.716	1052.34
8790	e1	15	BUSY	1052.34	1062.524
8791	e1	15	UNLOADING	1062.524	1072.535
8792	e1	15	TRANSPORTING	1072.535	1082.696
8793	e1	15	IDLE	1082.696	1313.525
8794	e1	15	LOADING	1313.525	1323.703
8795	e1	15	BUSY	1323.703	1334.244
8796	e1	15	UNLOADING	1334.244	1345.218
8797	e1	15	TRANSPORTING	1345.218	1355.463
8798	e1	15	SETUP	1355.463	1360.572
8799	e1	15	LOADING	1360.572	1371.004
8800	e1	15	BUSY	1371.004	1381.237
8801	e1	15	UNLOADING	1381.237	1392.127
8802	e1	15	TRANSPORTING	1392.127	1402.165
8803	e1	15	IDLE	1402.165	3452.176
8804	f1	15	IDLE	0	374.212
8805	f1	15	SETUP	374.212	386.704
8806	f1	15	LOADING	386.704	396.911
8807	f1	15	BUSY	396.911	453.741
8808	f1	15	UNLOADING	453.741	464.709
8809	f1	15	TRANSPORTING	464.709	474.715
8810	f1	15	LOADING	474.715	485.679
8811	f1	15	BUSY	485.679	545.848
8812	f1	15	UNLOADING	545.848	556.795
8813	f1	15	TRANSPORTING	556.795	567.732
8814	f1	15	IDLE	567.732	673.45
8815	f1	15	LOADING	673.45	683.847
8816	f1	15	BUSY	683.847	740.759
8817	f1	15	UNLOADING	740.759	751.053
8818	f1	15	TRANSPORTING	751.053	761.559
8819	f1	15	LOADING	761.559	771.675
8820	f1	15	BUSY	771.675	830.913
8821	f1	15	UNLOADING	830.913	841.573
8822	f1	15	TRANSPORTING	841.573	851.73
8823	f1	15	IDLE	851.73	982.074
8824	f1	15	SETUP	982.074	992.213
8825	f1	15	LOADING	992.213	1002.908
8826	f1	15	BUSY	1002.908	1013.714
8827	f1	15	UNLOADING	1013.714	1023.719
8828	f1	15	TRANSPORTING	1023.719	1034.242
8829	f1	15	SETUP	1034.242	1039.313
8830	f1	15	LOADING	1039.313	1049.795
8831	f1	15	BUSY	1049.795	1060.339
8832	f1	15	UNLOADING	1060.339	1070.916
8833	f1	15	TRANSPORTING	1070.916	1081.121
8834	f1	15	IDLE	1081.121	1313.525
8835	f1	15	LOADING	1313.525	1324.149
8836	f1	15	BUSY	1324.149	1334.334
8837	f1	15	UNLOADING	1334.334	1344.344
8838	f1	15	TRANSPORTING	1344.344	1354.505
8839	f1	15	SETUP	1354.505	1359.775
8840	f1	15	LOADING	1359.775	1370.749
8841	f1	15	BUSY	1370.749	1380.995
8842	f1	15	UNLOADING	1380.995	1391.389
8843	f1	15	TRANSPORTING	1391.389	1401.607
8844	f1	15	IDLE	1401.607	3452.176
8845	g1	15	IDLE	0	374.212
8846	g1	15	SETUP	374.212	386.704
8847	g1	15	LOADING	386.704	396.911
8848	g1	15	BUSY	396.911	453.741
8849	g1	15	UNLOADING	453.741	464.709
8850	g1	15	TRANSPORTING	464.709	474.715
8851	g1	15	SETUP	474.715	480.185
8852	g1	15	LOADING	480.185	491.132
8853	g1	15	BUSY	491.132	551.286
8854	g1	15	UNLOADING	551.286	561.683
8855	g1	15	TRANSPORTING	561.683	572.031
8856	g1	15	IDLE	572.031	673.45
8857	g1	15	LOADING	673.45	683.744
8858	g1	15	BUSY	683.744	741.53
8859	g1	15	UNLOADING	741.53	751.646
8860	g1	15	TRANSPORTING	751.646	762.417
8861	g1	15	LOADING	762.417	773.076
8862	g1	15	BUSY	773.076	828.939
8863	g1	15	UNLOADING	828.939	839.317
8864	g1	15	TRANSPORTING	839.317	849.457
8865	g1	15	IDLE	849.457	982.074
8866	g1	15	SETUP	982.074	995.04
8867	g1	15	LOADING	995.04	1005.045
8868	g1	15	BUSY	1005.045	1015.568
8869	g1	15	UNLOADING	1015.568	1026.312
8870	g1	15	TRANSPORTING	1026.312	1036.454
8871	g1	15	SETUP	1036.454	1041.726
8872	g1	15	LOADING	1041.726	1052.304
8873	g1	15	BUSY	1052.304	1062.508
8874	g1	15	UNLOADING	1062.508	1073.132
8875	g1	15	TRANSPORTING	1073.132	1083.316
8876	g1	15	IDLE	1083.316	1313.525
8877	g1	15	LOADING	1313.525	1323.536
8878	g1	15	BUSY	1323.536	1333.697
8879	g1	15	UNLOADING	1333.697	1343.875
8880	g1	15	TRANSPORTING	1343.875	1354.416
8881	g1	15	SETUP	1354.416	1359.538
8882	g1	15	LOADING	1359.538	1369.933
8883	g1	15	BUSY	1369.933	1380.15
8884	g1	15	UNLOADING	1380.15	1390.582
8885	g1	15	TRANSPORTING	1390.582	1400.816
8886	g1	15	IDLE	1400.816	3452.176
8887	a2	15	IDLE	0	1036.614
8888	a2	15	LOADING	1036.614	1058.076
8889	a2	15	BUSY	1058.076	1292.302
8890	a2	15	UNLOADING	1292.302	1336.062
8891	a2	15	TRANSPORTING	1336.062	1338.121
8892	a2	15	IDLE	1338.121	1355.463
8893	a2	15	LOADING	1355.463	1375.777
8894	a2	15	BUSY	1375.777	1609.286
8895	a2	15	UNLOADING	1609.286	1652.262
8896	a2	15	TRANSPORTING	1652.262	1654.303
8897	a2	15	IDLE	1654.303	1786.304
8898	a2	15	LOADING	1786.304	1806.66
8899	a2	15	BUSY	1806.66	2086.493
8900	a2	15	UNLOADING	2086.493	2127.425
8901	a2	15	TRANSPORTING	2127.425	2129.449
8902	a2	15	IDLE	2129.449	2503.491
8903	a2	15	LOADING	2503.491	2524.418
8904	a2	15	BUSY	2524.418	2790.72
8905	a2	15	UNLOADING	2790.72	2832.751
8906	a2	15	TRANSPORTING	2832.751	2834.943
8907	a2	15	IDLE	2834.943	2969.01
8908	a2	15	LOADING	2969.01	2990.186
8909	a2	15	BUSY	2990.186	3263.01
8910	a2	15	UNLOADING	3263.01	3306.943
8911	a2	15	TRANSPORTING	3306.943	3308.944
8912	a2	15	IDLE	3308.944	3452.176
8913	b2	15	IDLE	0	1083.316
8914	b2	15	LOADING	1083.316	1104.778
8915	b2	15	BUSY	1104.778	1339.005
8916	b2	15	UNLOADING	1339.005	1382.765
8917	b2	15	TRANSPORTING	1382.765	1384.823
8918	b2	15	IDLE	1384.823	1402.165
8919	b2	15	LOADING	1402.165	1422.479
8920	b2	15	BUSY	1422.479	1655.988
8921	b2	15	UNLOADING	1655.988	1698.964
8922	b2	15	TRANSPORTING	1698.964	1701.005
8923	b2	15	IDLE	1701.005	2054.685
8924	b2	15	LOADING	2054.685	2075.041
8925	b2	15	BUSY	2075.041	2354.874
8926	b2	15	UNLOADING	2354.874	2395.806
8927	b2	15	TRANSPORTING	2395.806	2397.83
8928	b2	15	IDLE	2397.83	3452.176
8929	c2	15	IDLE	0	1338.121
8930	c2	15	LOADING	1338.121	1354.217
8931	c2	15	BUSY	1354.217	1385.447
8932	c2	15	UNLOADING	1385.447	1400.759
8933	c2	15	TRANSPORTING	1400.759	1402.825
8934	c2	15	IDLE	1402.825	1654.303
8935	c2	15	LOADING	1654.303	1670.755
8936	c2	15	BUSY	1670.755	1700.773
8937	c2	15	UNLOADING	1700.773	1717.219
8938	c2	15	TRANSPORTING	1717.219	1719.407
8939	c2	15	LOADING	1719.407	1735.827
8940	c2	15	BUSY	1735.827	1768.639
8941	c2	15	UNLOADING	1768.639	1784.234
8942	c2	15	TRANSPORTING	1784.234	1786.304
8943	c2	15	IDLE	1786.304	1990.396
8944	c2	15	LOADING	1990.396	2005.837
8945	c2	15	BUSY	2005.837	2037.357
8946	c2	15	UNLOADING	2037.357	2052.531
8947	c2	15	TRANSPORTING	2052.531	2054.685
8948	c2	15	IDLE	2054.685	2439.436
8949	c2	15	LOADING	2439.436	2455.426
8950	c2	15	BUSY	2455.426	2485.896
8951	c2	15	UNLOADING	2485.896	2501.463
8952	c2	15	TRANSPORTING	2501.463	2503.491
8953	c2	15	IDLE	2503.491	2903.44
8954	c2	15	LOADING	2903.44	2919.482
8955	c2	15	BUSY	2919.482	2951.898
8956	c2	15	UNLOADING	2951.898	2966.905
8957	c2	15	TRANSPORTING	2966.905	2969.01
8958	c2	15	IDLE	2969.01	3452.176
8959	d2	15	IDLE	0	1384.823
8960	d2	15	LOADING	1384.823	1400.92
8961	d2	15	BUSY	1400.92	1432.15
8962	d2	15	UNLOADING	1432.15	1447.461
8963	d2	15	TRANSPORTING	1447.461	1449.528
8964	d2	15	IDLE	1449.528	1701.005
8965	d2	15	LOADING	1701.005	1717.457
8966	d2	15	BUSY	1717.457	1747.475
8967	d2	15	UNLOADING	1747.475	1763.921
8968	d2	15	TRANSPORTING	1763.921	1766.109
8969	d2	15	IDLE	1766.109	3452.176
8970	e2	15	IDLE	0	1402.825
8971	e2	15	SETUP	1402.825	1415.317
8972	e2	15	LOADING	1415.317	1425.525
8973	e2	15	BUSY	1425.525	1482.355
8974	e2	15	UNLOADING	1482.355	1493.323
8975	e2	15	TRANSPORTING	1493.323	1503.329
8976	e2	15	SETUP	1503.329	1515.821
8977	e2	15	LOADING	1515.821	1526.761
8978	e2	15	BUSY	1526.761	1586.97
8979	e2	15	UNLOADING	1586.97	1597.908
8980	e2	15	TRANSPORTING	1597.908	1608.305
8981	e2	15	SETUP	1608.305	1620.797
8982	e2	15	LOADING	1620.797	1631.091
8983	e2	15	BUSY	1631.091	1688.877
8984	e2	15	UNLOADING	1688.877	1698.992
8985	e2	15	TRANSPORTING	1698.992	1709.763
8986	e2	15	SETUP	1709.763	1714.841
8987	e2	15	LOADING	1714.841	1725.22
8988	e2	15	BUSY	1725.22	1780.988
8989	e2	15	UNLOADING	1780.988	1791.683
8990	e2	15	TRANSPORTING	1791.683	1802.488
8991	e2	15	SETUP	1802.488	1807.567
8992	e2	15	LOADING	1807.567	1818.09
8993	e2	15	BUSY	1818.09	1877.182
8994	e2	15	UNLOADING	1877.182	1887.324
8995	e2	15	TRANSPORTING	1887.324	1897.806
8996	e2	15	SETUP	1897.806	1902.884
8997	e2	15	LOADING	1902.884	1913.461
8998	e2	15	BUSY	1913.461	1969.588
8999	e2	15	UNLOADING	1969.588	1980.211
9000	e2	15	TRANSPORTING	1980.211	1990.396
9001	e2	15	SETUP	1990.396	1995.475
9002	e2	15	LOADING	1995.475	2005.636
9003	e2	15	BUSY	2005.636	2061.615
9004	e2	15	UNLOADING	2061.615	2072.155
9005	e2	15	TRANSPORTING	2072.155	2083.129
9006	e2	15	SETUP	2083.129	2088.208
9007	e2	15	LOADING	2088.208	2098.602
9008	e2	15	BUSY	2098.602	2154.799
9009	e2	15	UNLOADING	2154.799	2165.231
9010	e2	15	TRANSPORTING	2165.231	2175.464
9011	e2	15	SETUP	2175.464	2187.51
9012	e2	15	LOADING	2187.51	2198.102
9013	e2	15	BUSY	2198.102	2208.758
9014	e2	15	UNLOADING	2208.758	2218.877
9015	e2	15	TRANSPORTING	2218.877	2229.53
9016	e2	15	SETUP	2229.53	2241.576
9017	e2	15	LOADING	2241.576	2251.783
9018	e2	15	BUSY	2251.783	2262.157
9019	e2	15	UNLOADING	2262.157	2272.621
9020	e2	15	TRANSPORTING	2272.621	2282.954
9021	e2	15	SETUP	2282.954	2295
9022	e2	15	LOADING	2295	2305.504
9023	e2	15	BUSY	2305.504	2316.503
9024	e2	15	UNLOADING	2316.503	2327.134
9025	e2	15	TRANSPORTING	2327.134	2338.043
9026	e2	15	SETUP	2338.043	2350.633
9027	e2	15	LOADING	2350.633	2361.062
9028	e2	15	BUSY	2361.062	2417.756
9029	e2	15	UNLOADING	2417.756	2428.474
9030	e2	15	TRANSPORTING	2428.474	2439.436
9031	e2	15	SETUP	2439.436	2449.609
9032	e2	15	LOADING	2449.609	2460.158
9033	e2	15	BUSY	2460.158	2470.713
9034	e2	15	UNLOADING	2470.713	2481.301
9035	e2	15	TRANSPORTING	2481.301	2492.09
9036	e2	15	SETUP	2492.09	2502.263
9037	e2	15	LOADING	2502.263	2512.467
9038	e2	15	BUSY	2512.467	2522.722
9039	e2	15	UNLOADING	2522.722	2533.5
9040	e2	15	TRANSPORTING	2533.5	2543.725
9041	e2	15	SETUP	2543.725	2553.898
9042	e2	15	LOADING	2553.898	2564.702
9043	e2	15	BUSY	2564.702	2575.538
9044	e2	15	UNLOADING	2575.538	2585.701
9045	e2	15	TRANSPORTING	2585.701	2596.338
9046	e2	15	SETUP	2596.338	2609.096
9047	e2	15	LOADING	2609.096	2619.304
9048	e2	15	BUSY	2619.304	2679.146
9049	e2	15	UNLOADING	2679.146	2689.853
9050	e2	15	TRANSPORTING	2689.853	2700.576
9051	e2	15	SETUP	2700.576	2713.334
9052	e2	15	LOADING	2713.334	2724.321
9053	e2	15	BUSY	2724.321	2780.164
9054	e2	15	UNLOADING	2780.164	2790.874
9055	e2	15	TRANSPORTING	2790.874	2801.698
9056	e2	15	SETUP	2801.698	2814.456
9057	e2	15	LOADING	2814.456	2825.073
9058	e2	15	BUSY	2825.073	2882.723
9059	e2	15	UNLOADING	2882.723	2892.823
9060	e2	15	TRANSPORTING	2892.823	2903.44
9061	e2	15	SETUP	2903.44	2916.149
9062	e2	15	LOADING	2916.149	2926.222
9063	e2	15	BUSY	2926.222	2936.297
9064	e2	15	UNLOADING	2936.297	2946.976
9065	e2	15	TRANSPORTING	2946.976	2957.256
9066	e2	15	SETUP	2957.256	2969.966
9067	e2	15	LOADING	2969.966	2980.816
9068	e2	15	BUSY	2980.816	2991.17
9069	e2	15	UNLOADING	2991.17	3001.768
9070	e2	15	TRANSPORTING	3001.768	3012.06
9071	e2	15	SETUP	3012.06	3024.77
9072	e2	15	LOADING	3024.77	3035.514
9073	e2	15	BUSY	3035.514	3045.938
9074	e2	15	UNLOADING	3045.938	3056.313
9075	e2	15	TRANSPORTING	3056.313	3066.585
9076	e2	15	IDLE	3066.585	3308.944
9077	e2	15	SETUP	3308.944	3314.388
9078	e2	15	LOADING	3314.388	3324.432
9079	e2	15	BUSY	3324.432	3334.889
9080	e2	15	UNLOADING	3334.889	3345.752
9081	e2	15	TRANSPORTING	3345.752	3356.654
9082	e2	15	SETUP	3356.654	3362.097
9083	e2	15	LOADING	3362.097	3372.861
9084	e2	15	BUSY	3372.861	3383.289
9085	e2	15	UNLOADING	3383.289	3394.288
9086	e2	15	TRANSPORTING	3394.288	3404.35
9087	e2	15	SETUP	3404.35	3409.793
9088	e2	15	LOADING	3409.793	3420.36
9089	e2	15	BUSY	3420.36	3431.022
9090	e2	15	UNLOADING	3431.022	3441.93
9091	e2	15	TRANSPORTING	3441.93	3452.176
9092	a1	16	LOADING	0	21.462
9093	a1	16	BUSY	21.462	255.689
9094	a1	16	UNLOADING	255.689	299.448
9095	a1	16	TRANSPORTING	299.448	301.507
9096	a1	16	LOADING	301.507	321.82
9097	a1	16	BUSY	321.82	555.33
9098	a1	16	UNLOADING	555.33	598.306
9099	a1	16	TRANSPORTING	598.306	600.347
9100	a1	16	LOADING	600.347	620.703
9101	a1	16	BUSY	620.703	857.862
9102	a1	16	UNLOADING	857.862	898.794
9103	a1	16	TRANSPORTING	898.794	900.818
9104	a1	16	LOADING	900.818	921.745
9105	a1	16	BUSY	921.745	1188.047
9106	a1	16	UNLOADING	1188.047	1230.078
9107	a1	16	TRANSPORTING	1230.078	1232.27
9108	a1	16	LOADING	1232.27	1253.446
9109	a1	16	BUSY	1253.446	1526.27
9110	a1	16	UNLOADING	1526.27	1570.203
9111	a1	16	TRANSPORTING	1570.203	1572.205
9112	a1	16	LOADING	1572.205	1593.651
9113	a1	16	BUSY	1593.651	1873.822
9114	a1	16	UNLOADING	1873.822	1916.29
9115	a1	16	TRANSPORTING	1916.29	1918.409
9116	a1	16	IDLE	1918.409	4541.691
9117	b1	16	IDLE	0	16
9118	b1	16	LOADING	16	37.462
9119	b1	16	BUSY	37.462	271.689
9120	b1	16	UNLOADING	271.689	315.448
9121	b1	16	TRANSPORTING	315.448	317.507
9122	b1	16	LOADING	317.507	337.82
9123	b1	16	BUSY	337.82	571.33
9124	b1	16	UNLOADING	571.33	614.306
9125	b1	16	TRANSPORTING	614.306	616.347
9126	b1	16	LOADING	616.347	636.703
9127	b1	16	BUSY	636.703	873.862
9128	b1	16	UNLOADING	873.862	914.794
9129	b1	16	TRANSPORTING	914.794	916.818
9130	b1	16	LOADING	916.818	937.745
9131	b1	16	BUSY	937.745	1204.047
9132	b1	16	UNLOADING	1204.047	1246.078
9133	b1	16	TRANSPORTING	1246.078	1248.27
9134	b1	16	LOADING	1248.27	1269.446
9135	b1	16	BUSY	1269.446	1542.27
9136	b1	16	UNLOADING	1542.27	1586.203
9137	b1	16	TRANSPORTING	1586.203	1588.205
9138	b1	16	LOADING	1588.205	1609.651
9139	b1	16	BUSY	1609.651	1889.822
9140	b1	16	UNLOADING	1889.822	1932.29
9141	b1	16	TRANSPORTING	1932.29	1934.409
9142	b1	16	IDLE	1934.409	4541.691
9143	c1	16	IDLE	0	301.507
9144	c1	16	LOADING	301.507	317.603
9145	c1	16	BUSY	317.603	348.833
9146	c1	16	UNLOADING	348.833	364.145
9147	c1	16	TRANSPORTING	364.145	366.212
9148	c1	16	IDLE	366.212	466.715
9149	c1	16	LOADING	466.715	483.167
9150	c1	16	BUSY	483.167	513.185
9151	c1	16	UNLOADING	513.185	529.631
9152	c1	16	TRANSPORTING	529.631	531.819
9153	c1	16	IDLE	531.819	564.031
9154	c1	16	LOADING	564.031	580.452
9155	c1	16	BUSY	580.452	613.263
9156	c1	16	UNLOADING	613.263	628.859
9157	c1	16	TRANSPORTING	628.859	630.928
9158	c1	16	LOADING	630.928	646.369
9159	c1	16	BUSY	646.369	677.889
9160	c1	16	UNLOADING	677.889	693.063
9161	c1	16	TRANSPORTING	693.063	695.217
9162	c1	16	IDLE	695.217	760.874
9163	c1	16	LOADING	760.874	776.864
9164	c1	16	BUSY	776.864	807.334
9165	c1	16	UNLOADING	807.334	822.902
9166	c1	16	TRANSPORTING	822.902	824.929
9167	c1	16	IDLE	824.929	856.596
9168	c1	16	LOADING	856.596	872.638
9169	c1	16	BUSY	872.638	905.054
9170	c1	16	UNLOADING	905.054	920.062
9171	c1	16	TRANSPORTING	920.062	922.166
9172	c1	16	LOADING	922.166	938.282
9173	c1	16	BUSY	938.282	968.708
9174	c1	16	UNLOADING	968.708	984.431
9175	c1	16	TRANSPORTING	984.431	986.54
9176	c1	16	IDLE	986.54	1062.046
9177	c1	16	LOADING	1062.046	1077.911
9178	c1	16	BUSY	1077.911	1108.526
9179	c1	16	UNLOADING	1108.526	1124.461
9180	c1	16	TRANSPORTING	1124.461	1126.498
9181	c1	16	IDLE	1126.498	1153.753
9182	c1	16	LOADING	1153.753	1168.769
9183	c1	16	BUSY	1168.769	1199.252
9184	c1	16	UNLOADING	1199.252	1214.519
9185	c1	16	TRANSPORTING	1214.519	1216.627
9186	c1	16	IDLE	1216.627	4541.691
9187	d1	16	IDLE	0	317.507
9188	d1	16	LOADING	317.507	333.603
9189	d1	16	BUSY	333.603	364.833
9190	d1	16	UNLOADING	364.833	380.145
9191	d1	16	TRANSPORTING	380.145	382.212
9192	d1	16	IDLE	382.212	600.347
9193	d1	16	LOADING	600.347	616.798
9194	d1	16	BUSY	616.798	646.817
9195	d1	16	UNLOADING	646.817	663.262
9196	d1	16	TRANSPORTING	663.262	665.45
9197	d1	16	IDLE	665.45	900.818
9198	d1	16	LOADING	900.818	917.239
9199	d1	16	BUSY	917.239	950.05
9200	d1	16	UNLOADING	950.05	965.646
9201	d1	16	TRANSPORTING	965.646	967.716
9202	d1	16	IDLE	967.716	4541.691
9203	e1	16	IDLE	0	366.212
9204	e1	16	SETUP	366.212	378.704
9205	e1	16	LOADING	378.704	388.911
9206	e1	16	BUSY	388.911	445.741
9207	e1	16	UNLOADING	445.741	456.709
9208	e1	16	TRANSPORTING	456.709	466.715
9209	e1	16	SETUP	466.715	472.185
9210	e1	16	LOADING	472.185	483.132
9211	e1	16	BUSY	483.132	543.286
9212	e1	16	UNLOADING	543.286	553.683
9213	e1	16	TRANSPORTING	553.683	564.031
9214	e1	16	IDLE	564.031	665.45
9215	e1	16	SETUP	665.45	670.704
9216	e1	16	LOADING	670.704	680.82
9217	e1	16	BUSY	680.82	740.057
9218	e1	16	UNLOADING	740.057	750.717
9219	e1	16	TRANSPORTING	750.717	760.874
9220	e1	16	SETUP	760.874	765.944
9221	e1	16	LOADING	765.944	776.639
9222	e1	16	BUSY	776.639	836.068
9223	e1	16	UNLOADING	836.068	846.073
9224	e1	16	TRANSPORTING	846.073	856.596
9225	e1	16	IDLE	856.596	967.716
9226	e1	16	SETUP	967.716	972.787
9227	e1	16	LOADING	972.787	983.268
9228	e1	16	BUSY	983.268	1041.264
9229	e1	16	UNLOADING	1041.264	1051.841
9230	e1	16	TRANSPORTING	1051.841	1062.046
9231	e1	16	LOADING	1062.046	1072.669
9232	e1	16	BUSY	1072.669	1128.685
9233	e1	16	UNLOADING	1128.685	1138.695
9234	e1	16	TRANSPORTING	1138.695	1148.857
9235	e1	16	IDLE	1148.857	1232.27
9236	e1	16	SETUP	1232.27	1242.811
9237	e1	16	LOADING	1242.811	1253.784
9238	e1	16	BUSY	1253.784	1264.03
9239	e1	16	UNLOADING	1264.03	1274.424
9240	e1	16	TRANSPORTING	1274.424	1284.642
9241	e1	16	SETUP	1284.642	1289.759
9242	e1	16	LOADING	1289.759	1300.648
9243	e1	16	BUSY	1300.648	1310.687
9244	e1	16	UNLOADING	1310.687	1321.279
9245	e1	16	TRANSPORTING	1321.279	1331.934
9246	e1	16	IDLE	1331.934	1572.205
9247	e1	16	SETUP	1572.205	1577.531
9248	e1	16	LOADING	1577.531	1588.515
9249	e1	16	BUSY	1588.515	1598.722
9250	e1	16	UNLOADING	1598.722	1609.097
9251	e1	16	TRANSPORTING	1609.097	1619.56
9252	e1	16	SETUP	1619.56	1624.782
9253	e1	16	LOADING	1624.782	1635.286
9254	e1	16	BUSY	1635.286	1646.285
9255	e1	16	UNLOADING	1646.285	1656.915
9256	e1	16	TRANSPORTING	1656.915	1667.825
9257	e1	16	IDLE	1667.825	1918.409
9258	e1	16	SETUP	1918.409	1923.654
9259	e1	16	LOADING	1923.654	1934.083
9260	e1	16	BUSY	1934.083	1944.391
9261	e1	16	UNLOADING	1944.391	1955.109
9262	e1	16	TRANSPORTING	1955.109	1966.071
9263	e1	16	LOADING	1966.071	1976.28
9264	e1	16	BUSY	1976.28	1986.453
9265	e1	16	UNLOADING	1986.453	1997.002
9266	e1	16	TRANSPORTING	1997.002	2007.557
9267	e1	16	IDLE	2007.557	4541.691
9268	f1	16	IDLE	0	366.212
9269	f1	16	SETUP	366.212	378.704
9270	f1	16	LOADING	378.704	388.911
9271	f1	16	BUSY	388.911	445.741
9272	f1	16	UNLOADING	445.741	456.709
9273	f1	16	TRANSPORTING	456.709	466.715
9274	f1	16	SETUP	466.715	472.185
9275	f1	16	LOADING	472.185	483.132
9276	f1	16	BUSY	483.132	543.286
9277	f1	16	UNLOADING	543.286	553.683
9278	f1	16	TRANSPORTING	553.683	564.031
9279	f1	16	IDLE	564.031	665.45
9280	f1	16	SETUP	665.45	670.704
9281	f1	16	LOADING	670.704	680.82
9282	f1	16	BUSY	680.82	740.057
9283	f1	16	UNLOADING	740.057	750.717
9284	f1	16	TRANSPORTING	750.717	760.874
9285	f1	16	SETUP	760.874	765.944
9286	f1	16	LOADING	765.944	776.639
9287	f1	16	BUSY	776.639	836.068
9288	f1	16	UNLOADING	836.068	846.073
9289	f1	16	TRANSPORTING	846.073	856.596
9290	f1	16	IDLE	856.596	967.716
9291	f1	16	SETUP	967.716	972.787
9292	f1	16	LOADING	972.787	983.268
9293	f1	16	BUSY	983.268	1041.264
9294	f1	16	UNLOADING	1041.264	1051.841
9295	f1	16	TRANSPORTING	1051.841	1062.046
9296	f1	16	SETUP	1062.046	1067.138
9297	f1	16	LOADING	1067.138	1077.149
9298	f1	16	BUSY	1077.149	1133.034
9299	f1	16	UNLOADING	1133.034	1143.212
9300	f1	16	TRANSPORTING	1143.212	1153.753
9301	f1	16	IDLE	1153.753	1232.27
9302	f1	16	SETUP	1232.27	1244.565
9303	f1	16	LOADING	1244.565	1254.959
9304	f1	16	BUSY	1254.959	1265.177
9305	f1	16	UNLOADING	1265.177	1275.609
9306	f1	16	TRANSPORTING	1275.609	1285.842
9307	f1	16	SETUP	1285.842	1290.861
9308	f1	16	LOADING	1290.861	1301.454
9309	f1	16	BUSY	1301.454	1312.109
9310	f1	16	UNLOADING	1312.109	1322.229
9311	f1	16	TRANSPORTING	1322.229	1332.881
9312	f1	16	IDLE	1332.881	1572.205
9313	f1	16	SETUP	1572.205	1577.308
9314	f1	16	LOADING	1577.308	1587.683
9315	f1	16	BUSY	1587.683	1598.146
9316	f1	16	UNLOADING	1598.146	1608.48
9317	f1	16	TRANSPORTING	1608.48	1618.923
9318	f1	16	SETUP	1618.923	1624.422
9319	f1	16	LOADING	1624.422	1635.053
9320	f1	16	BUSY	1635.053	1645.962
9321	f1	16	UNLOADING	1645.962	1656.47
9322	f1	16	TRANSPORTING	1656.47	1666.961
9323	f1	16	IDLE	1666.961	1918.409
9324	f1	16	SETUP	1918.409	1923.563
9325	f1	16	LOADING	1923.563	1934.28
9326	f1	16	BUSY	1934.28	1945.242
9327	f1	16	UNLOADING	1945.242	1955.452
9328	f1	16	TRANSPORTING	1955.452	1965.625
9329	f1	16	LOADING	1965.625	1976.173
9330	f1	16	BUSY	1976.173	1986.729
9331	f1	16	UNLOADING	1986.729	1997.317
9332	f1	16	TRANSPORTING	1997.317	2008.106
9333	f1	16	IDLE	2008.106	4541.691
9334	g1	16	IDLE	0	366.212
9335	g1	16	SETUP	366.212	378.704
9336	g1	16	LOADING	378.704	388.911
9337	g1	16	BUSY	388.911	445.741
9338	g1	16	UNLOADING	445.741	456.709
9339	g1	16	TRANSPORTING	456.709	466.715
9340	g1	16	SETUP	466.715	472.185
9341	g1	16	LOADING	472.185	483.132
9342	g1	16	BUSY	483.132	543.286
9343	g1	16	UNLOADING	543.286	553.683
9344	g1	16	TRANSPORTING	553.683	564.031
9345	g1	16	IDLE	564.031	665.45
9346	g1	16	SETUP	665.45	670.704
9347	g1	16	LOADING	670.704	680.82
9348	g1	16	BUSY	680.82	740.057
9349	g1	16	UNLOADING	740.057	750.717
9350	g1	16	TRANSPORTING	750.717	760.874
9351	g1	16	SETUP	760.874	765.944
9352	g1	16	LOADING	765.944	776.639
9353	g1	16	BUSY	776.639	836.068
9354	g1	16	UNLOADING	836.068	846.073
9355	g1	16	TRANSPORTING	846.073	856.596
9356	g1	16	IDLE	856.596	967.716
9357	g1	16	SETUP	967.716	972.787
9358	g1	16	LOADING	972.787	983.268
9359	g1	16	BUSY	983.268	1041.264
9360	g1	16	UNLOADING	1041.264	1051.841
9361	g1	16	TRANSPORTING	1051.841	1062.046
9362	g1	16	LOADING	1062.046	1072.669
9363	g1	16	BUSY	1072.669	1128.685
9364	g1	16	UNLOADING	1128.685	1138.695
9365	g1	16	TRANSPORTING	1138.695	1148.857
9366	g1	16	IDLE	1148.857	1232.27
9367	g1	16	SETUP	1232.27	1242.811
9368	g1	16	LOADING	1242.811	1253.784
9369	g1	16	BUSY	1253.784	1264.03
9370	g1	16	UNLOADING	1264.03	1274.424
9371	g1	16	TRANSPORTING	1274.424	1284.642
9372	g1	16	SETUP	1284.642	1289.759
9373	g1	16	LOADING	1289.759	1300.648
9374	g1	16	BUSY	1300.648	1310.687
9375	g1	16	UNLOADING	1310.687	1321.279
9376	g1	16	TRANSPORTING	1321.279	1331.934
9377	g1	16	IDLE	1331.934	1572.205
9378	g1	16	SETUP	1572.205	1577.531
9379	g1	16	LOADING	1577.531	1588.515
9380	g1	16	BUSY	1588.515	1598.722
9381	g1	16	UNLOADING	1598.722	1609.097
9382	g1	16	TRANSPORTING	1609.097	1619.56
9383	g1	16	SETUP	1619.56	1624.782
9384	g1	16	LOADING	1624.782	1635.286
9385	g1	16	BUSY	1635.286	1646.285
9386	g1	16	UNLOADING	1646.285	1656.915
9387	g1	16	TRANSPORTING	1656.915	1667.825
9388	g1	16	IDLE	1667.825	1918.409
9389	g1	16	SETUP	1918.409	1923.654
9390	g1	16	LOADING	1923.654	1934.083
9391	g1	16	BUSY	1934.083	1944.391
9392	g1	16	UNLOADING	1944.391	1955.109
9393	g1	16	TRANSPORTING	1955.109	1966.071
9394	g1	16	SETUP	1966.071	1971.157
9395	g1	16	LOADING	1971.157	1981.706
9396	g1	16	BUSY	1981.706	1992.262
9397	g1	16	UNLOADING	1992.262	2002.849
9398	g1	16	TRANSPORTING	2002.849	2013.639
9399	g1	16	IDLE	2013.639	4541.691
9400	a2	16	IDLE	0	1285.842
9401	a2	16	LOADING	1285.842	1307.304
9402	a2	16	BUSY	1307.304	1541.531
9403	a2	16	UNLOADING	1541.531	1585.29
9404	a2	16	TRANSPORTING	1585.29	1587.349
9405	a2	16	IDLE	1587.349	1619.56
9406	a2	16	LOADING	1619.56	1639.873
9407	a2	16	BUSY	1639.873	1873.383
9408	a2	16	UNLOADING	1873.383	1916.359
9409	a2	16	TRANSPORTING	1916.359	1918.4
9410	a2	16	IDLE	1918.4	1966.071
9411	a2	16	LOADING	1966.071	1986.427
9412	a2	16	BUSY	1986.427	2223.586
9413	a2	16	UNLOADING	2223.586	2264.519
9414	a2	16	TRANSPORTING	2264.519	2266.543
9415	a2	16	LOADING	2266.543	2287.469
9416	a2	16	BUSY	2287.469	2553.771
9417	a2	16	UNLOADING	2553.771	2595.802
9418	a2	16	TRANSPORTING	2595.802	2597.994
9419	a2	16	LOADING	2597.994	2619.17
9420	a2	16	BUSY	2619.17	2891.995
9421	a2	16	UNLOADING	2891.995	2935.927
9422	a2	16	TRANSPORTING	2935.927	2937.929
9423	a2	16	IDLE	2937.929	3328.126
9424	a2	16	LOADING	3328.126	3349.572
9425	a2	16	BUSY	3349.572	3629.744
9426	a2	16	UNLOADING	3629.744	3672.211
9427	a2	16	TRANSPORTING	3672.211	3674.33
9428	a2	16	IDLE	3674.33	4070.628
9429	a2	16	LOADING	4070.628	4091.836
9430	a2	16	BUSY	4091.836	4355.858
9431	a2	16	UNLOADING	4355.858	4397.551
9432	a2	16	TRANSPORTING	4397.551	4399.56
9433	a2	16	IDLE	4399.56	4541.691
9434	b2	16	IDLE	0	1332.881
9435	b2	16	LOADING	1332.881	1354.343
9436	b2	16	BUSY	1354.343	1588.57
9437	b2	16	UNLOADING	1588.57	1632.329
9438	b2	16	TRANSPORTING	1632.329	1634.388
9439	b2	16	IDLE	1634.388	1667.825
9440	b2	16	LOADING	1667.825	1688.138
9441	b2	16	BUSY	1688.138	1921.648
9442	b2	16	UNLOADING	1921.648	1964.624
9443	b2	16	TRANSPORTING	1964.624	1966.665
9444	b2	16	IDLE	1966.665	2013.639
9445	b2	16	LOADING	2013.639	2033.995
9446	b2	16	BUSY	2033.995	2271.154
9447	b2	16	UNLOADING	2271.154	2312.086
9448	b2	16	TRANSPORTING	2312.086	2314.11
9449	b2	16	LOADING	2314.11	2335.037
9450	b2	16	BUSY	2335.037	2601.339
9451	b2	16	UNLOADING	2601.339	2643.37
9452	b2	16	TRANSPORTING	2643.37	2645.562
9453	b2	16	IDLE	2645.562	3614.673
9454	b2	16	LOADING	3614.673	3635.849
9455	b2	16	BUSY	3635.849	3908.674
9456	b2	16	UNLOADING	3908.674	3952.606
9457	b2	16	TRANSPORTING	3952.606	3954.608
9458	b2	16	IDLE	3954.608	4541.691
9459	c2	16	IDLE	0	1587.349
9460	c2	16	LOADING	1587.349	1603.445
9461	c2	16	BUSY	1603.445	1634.675
9462	c2	16	UNLOADING	1634.675	1649.987
9463	c2	16	TRANSPORTING	1649.987	1652.054
9464	c2	16	IDLE	1652.054	1918.4
9465	c2	16	LOADING	1918.4	1934.852
9466	c2	16	BUSY	1934.852	1964.87
9467	c2	16	UNLOADING	1964.87	1981.315
9468	c2	16	TRANSPORTING	1981.315	1983.503
9469	c2	16	LOADING	1983.503	1999.924
9470	c2	16	BUSY	1999.924	2032.735
9471	c2	16	UNLOADING	2032.735	2048.331
9472	c2	16	TRANSPORTING	2048.331	2050.401
9473	c2	16	IDLE	2050.401	2231.974
9474	c2	16	LOADING	2231.974	2247.415
9475	c2	16	BUSY	2247.415	2278.935
9476	c2	16	UNLOADING	2278.935	2294.109
9477	c2	16	TRANSPORTING	2294.109	2296.263
9478	c2	16	IDLE	2296.263	2314.11
9479	c2	16	LOADING	2314.11	2330.1
9480	c2	16	BUSY	2330.1	2360.57
9481	c2	16	UNLOADING	2360.57	2376.138
9482	c2	16	TRANSPORTING	2376.138	2378.166
9483	c2	16	IDLE	2378.166	2519.69
9484	c2	16	LOADING	2519.69	2535.732
9485	c2	16	BUSY	2535.732	2568.148
9486	c2	16	UNLOADING	2568.148	2583.155
9487	c2	16	TRANSPORTING	2583.155	2585.26
9488	c2	16	IDLE	2585.26	3263.752
9489	c2	16	LOADING	3263.752	3279.868
9490	c2	16	BUSY	3279.868	3310.294
9491	c2	16	UNLOADING	3310.294	3326.017
9492	c2	16	TRANSPORTING	3326.017	3328.126
9493	c2	16	IDLE	3328.126	3550.221
9494	c2	16	LOADING	3550.221	3566.087
9495	c2	16	BUSY	3566.087	3596.701
9496	c2	16	UNLOADING	3596.701	3612.636
9497	c2	16	TRANSPORTING	3612.636	3614.673
9498	c2	16	IDLE	3614.673	4007.754
9499	c2	16	LOADING	4007.754	4022.77
9500	c2	16	BUSY	4022.77	4053.253
9501	c2	16	UNLOADING	4053.253	4068.52
9502	c2	16	TRANSPORTING	4068.52	4070.628
9503	c2	16	IDLE	4070.628	4541.691
9504	d2	16	IDLE	0	1634.388
9505	d2	16	LOADING	1634.388	1650.484
9506	d2	16	BUSY	1650.484	1681.714
9507	d2	16	UNLOADING	1681.714	1697.026
9508	d2	16	TRANSPORTING	1697.026	1699.093
9509	d2	16	IDLE	1699.093	1950.255
9510	d2	16	LOADING	1950.255	1966.706
9511	d2	16	BUSY	1966.706	1996.725
9512	d2	16	UNLOADING	1996.725	2013.17
9513	d2	16	TRANSPORTING	2013.17	2015.358
9514	d2	16	IDLE	2015.358	2266.543
9515	d2	16	LOADING	2266.543	2282.963
9516	d2	16	BUSY	2282.963	2315.775
9517	d2	16	UNLOADING	2315.775	2331.37
9518	d2	16	TRANSPORTING	2331.37	2333.44
9519	d2	16	IDLE	2333.44	4541.691
9520	e2	16	IDLE	0	1652.054
9521	e2	16	SETUP	1652.054	1664.546
9522	e2	16	LOADING	1664.546	1674.753
9523	e2	16	BUSY	1674.753	1731.583
9524	e2	16	UNLOADING	1731.583	1742.551
9525	e2	16	TRANSPORTING	1742.551	1752.557
9526	e2	16	SETUP	1752.557	1765.049
9527	e2	16	LOADING	1765.049	1775.989
9528	e2	16	BUSY	1775.989	1836.199
9529	e2	16	UNLOADING	1836.199	1847.136
9530	e2	16	TRANSPORTING	1847.136	1857.533
9531	e2	16	SETUP	1857.533	1862.68
9532	e2	16	LOADING	1862.68	1873.186
9533	e2	16	BUSY	1873.186	1928.824
9534	e2	16	UNLOADING	1928.824	1939.595
9535	e2	16	TRANSPORTING	1939.595	1950.255
9536	e2	16	SETUP	1950.255	1955.444
9537	e2	16	LOADING	1955.444	1965.584
9538	e2	16	BUSY	1965.584	2024.406
9539	e2	16	UNLOADING	2024.406	2035.211
9540	e2	16	TRANSPORTING	2035.211	2045.216
9541	e2	16	SETUP	2045.216	2050.405
9542	e2	16	LOADING	2050.405	2061.149
9543	e2	16	BUSY	2061.149	2116.93
9544	e2	16	UNLOADING	2116.93	2127.412
9545	e2	16	TRANSPORTING	2127.412	2137.957
9546	e2	16	SETUP	2137.957	2143.146
9547	e2	16	LOADING	2143.146	2153.351
9548	e2	16	BUSY	2153.351	2211.779
9549	e2	16	UNLOADING	2211.779	2221.964
9550	e2	16	TRANSPORTING	2221.964	2231.974
9551	e2	16	SETUP	2231.974	2237.063
9552	e2	16	LOADING	2237.063	2247.604
9553	e2	16	BUSY	2247.604	2307.96
9554	e2	16	UNLOADING	2307.96	2318.205
9555	e2	16	TRANSPORTING	2318.205	2328.6
9556	e2	16	SETUP	2328.6	2333.816
9557	e2	16	LOADING	2333.816	2344.049
9558	e2	16	BUSY	2344.049	2403.944
9559	e2	16	UNLOADING	2403.944	2413.982
9560	e2	16	TRANSPORTING	2413.982	2424.574
9561	e2	16	SETUP	2424.574	2429.79
9562	e2	16	LOADING	2429.79	2439.91
9563	e2	16	BUSY	2439.91	2498.499
9564	e2	16	UNLOADING	2498.499	2509.483
9565	e2	16	TRANSPORTING	2509.483	2519.69
9566	e2	16	SETUP	2519.69	2524.921
9567	e2	16	LOADING	2524.921	2535.255
9568	e2	16	BUSY	2535.255	2592.693
9569	e2	16	UNLOADING	2592.693	2603.197
9570	e2	16	TRANSPORTING	2603.197	2614.196
9571	e2	16	SETUP	2614.196	2627.287
9572	e2	16	LOADING	2627.287	2637.795
9573	e2	16	BUSY	2637.795	2648.286
9574	e2	16	UNLOADING	2648.286	2658.715
9575	e2	16	TRANSPORTING	2658.715	2669.023
9576	e2	16	SETUP	2669.023	2682.115
9577	e2	16	LOADING	2682.115	2693.077
9578	e2	16	BUSY	2693.077	2703.287
9579	e2	16	UNLOADING	2703.287	2713.459
9580	e2	16	TRANSPORTING	2713.459	2724.008
9581	e2	16	SETUP	2724.008	2729.302
9582	e2	16	LOADING	2729.302	2740.091
9583	e2	16	BUSY	2740.091	2750.79
9584	e2	16	UNLOADING	2750.79	2760.995
9585	e2	16	TRANSPORTING	2760.995	2771.25
9586	e2	16	SETUP	2771.25	2776.362
9587	e2	16	LOADING	2776.362	2787.346
9588	e2	16	BUSY	2787.346	2798.149
9589	e2	16	UNLOADING	2798.149	2808.986
9590	e2	16	TRANSPORTING	2808.986	2819.149
9591	e2	16	SETUP	2819.149	2824.261
9592	e2	16	LOADING	2824.261	2834.27
9593	e2	16	BUSY	2834.27	2844.901
9594	e2	16	UNLOADING	2844.901	2855.109
9595	e2	16	TRANSPORTING	2855.109	2865.989
9596	e2	16	SETUP	2865.989	2871.102
9597	e2	16	LOADING	2871.102	2881.825
9598	e2	16	BUSY	2881.825	2892.335
9599	e2	16	UNLOADING	2892.335	2903.322
9600	e2	16	TRANSPORTING	2903.322	2913.475
9601	e2	16	SETUP	2913.475	2924.299
9602	e2	16	LOADING	2924.299	2934.423
9603	e2	16	BUSY	2934.423	2992.816
9604	e2	16	UNLOADING	2992.816	3003.298
9605	e2	16	TRANSPORTING	3003.298	3013.398
9606	e2	16	SETUP	3013.398	3025.431
9607	e2	16	LOADING	3025.431	3036.023
9608	e2	16	BUSY	3036.023	3046.096
9609	e2	16	UNLOADING	3046.096	3056.17
9610	e2	16	TRANSPORTING	3056.17	3066.85
9611	e2	16	SETUP	3066.85	3072.152
9612	e2	16	LOADING	3072.152	3083.001
9613	e2	16	BUSY	3083.001	3093.355
9614	e2	16	UNLOADING	3093.355	3103.954
9615	e2	16	TRANSPORTING	3103.954	3114.246
9616	e2	16	SETUP	3114.246	3119.548
9617	e2	16	LOADING	3119.548	3130.292
9618	e2	16	BUSY	3130.292	3140.715
9619	e2	16	UNLOADING	3140.715	3151.091
9620	e2	16	TRANSPORTING	3151.091	3161.363
9621	e2	16	SETUP	3161.363	3174.427
9622	e2	16	LOADING	3174.427	3184.47
9623	e2	16	BUSY	3184.47	3241.988
9624	e2	16	UNLOADING	3241.988	3252.85
9625	e2	16	TRANSPORTING	3252.85	3263.752
9626	e2	16	SETUP	3263.752	3269.134
9627	e2	16	LOADING	3269.134	3279.562
9628	e2	16	BUSY	3279.562	3340.057
9629	e2	16	UNLOADING	3340.057	3350.119
9630	e2	16	TRANSPORTING	3350.119	3360.705
9631	e2	16	SETUP	3360.705	3366.087
9632	e2	16	LOADING	3366.087	3376.749
9633	e2	16	BUSY	3376.749	3436.739
9634	e2	16	UNLOADING	3436.739	3446.986
9635	e2	16	TRANSPORTING	3446.986	3457.234
9636	e2	16	SETUP	3457.234	3462.403
9637	e2	16	LOADING	3462.403	3473.011
9638	e2	16	BUSY	3473.011	3529.745
9639	e2	16	UNLOADING	3529.745	3539.77
9640	e2	16	TRANSPORTING	3539.77	3550.221
9641	e2	16	SETUP	3550.221	3555.453
9642	e2	16	LOADING	3555.453	3565.63
9643	e2	16	BUSY	3565.63	3624.349
9644	e2	16	UNLOADING	3624.349	3635.064
9645	e2	16	TRANSPORTING	3635.064	3645.808
9646	e2	16	SETUP	3645.808	3651.04
9647	e2	16	LOADING	3651.04	3661.63
9648	e2	16	BUSY	3661.63	3720.172
9649	e2	16	UNLOADING	3720.172	3730.282
9650	e2	16	TRANSPORTING	3730.282	3741.057
9651	e2	16	SETUP	3741.057	3754.113
9652	e2	16	LOADING	3754.113	3764.744
9653	e2	16	BUSY	3764.744	3775.673
9654	e2	16	UNLOADING	3775.673	3785.869
9655	e2	16	TRANSPORTING	3785.869	3796.624
9656	e2	16	SETUP	3796.624	3809.681
9657	e2	16	LOADING	3809.681	3819.723
9658	e2	16	BUSY	3819.723	3830.102
9659	e2	16	UNLOADING	3830.102	3840.888
9660	e2	16	TRANSPORTING	3840.888	3851.601
9661	e2	16	SETUP	3851.601	3864.658
9662	e2	16	LOADING	3864.658	3875.42
9663	e2	16	BUSY	3875.42	3885.45
9664	e2	16	UNLOADING	3885.45	3895.766
9665	e2	16	TRANSPORTING	3895.766	3906.434
9666	e2	16	SETUP	3906.434	3918.914
9667	e2	16	LOADING	3918.914	3929.658
9668	e2	16	BUSY	3929.658	3986.667
9669	e2	16	UNLOADING	3986.667	3997.431
9670	e2	16	TRANSPORTING	3997.431	4007.754
9671	e2	16	SETUP	4007.754	4018.232
9672	e2	16	LOADING	4018.232	4028.363
9673	e2	16	BUSY	4028.363	4038.395
9674	e2	16	UNLOADING	4038.395	4048.84
9675	e2	16	TRANSPORTING	4048.84	4059.531
9676	e2	16	SETUP	4059.531	4070.01
9677	e2	16	LOADING	4070.01	4080.788
9678	e2	16	BUSY	4080.788	4091.076
9679	e2	16	UNLOADING	4091.076	4101.857
9680	e2	16	TRANSPORTING	4101.857	4112.824
9681	e2	16	SETUP	4112.824	4117.943
9682	e2	16	LOADING	4117.943	4128.388
9683	e2	16	BUSY	4128.388	4138.518
9684	e2	16	UNLOADING	4138.518	4148.753
9685	e2	16	TRANSPORTING	4148.753	4159.409
9686	e2	16	IDLE	4159.409	4399.56
9687	e2	16	SETUP	4399.56	4404.838
9688	e2	16	LOADING	4404.838	4415.088
9689	e2	16	BUSY	4415.088	4426.009
9690	e2	16	UNLOADING	4426.009	4436.732
9691	e2	16	TRANSPORTING	4436.732	4447.509
9692	e2	16	SETUP	4447.509	4452.787
9693	e2	16	LOADING	4452.787	4462.963
9694	e2	16	BUSY	4462.963	4473.408
9695	e2	16	UNLOADING	4473.408	4484.237
9696	e2	16	TRANSPORTING	4484.237	4494.839
9697	e2	16	SETUP	4494.839	4500.117
9698	e2	16	LOADING	4500.117	4510.421
9699	e2	16	BUSY	4510.421	4520.486
9700	e2	16	UNLOADING	4520.486	4531.424
9701	e2	16	TRANSPORTING	4531.424	4541.691
9702	a1	17	IDLE	0	8
9703	a1	17	LOADING	8	29.462
9704	a1	17	BUSY	29.462	263.689
9705	a1	17	UNLOADING	263.689	307.448
9706	a1	17	TRANSPORTING	307.448	309.507
9707	a1	17	LOADING	309.507	329.82
9708	a1	17	BUSY	329.82	563.33
9709	a1	17	UNLOADING	563.33	606.306
9710	a1	17	TRANSPORTING	606.306	608.347
9711	a1	17	LOADING	608.347	628.703
9712	a1	17	BUSY	628.703	908.536
9713	a1	17	UNLOADING	908.536	949.468
9714	a1	17	TRANSPORTING	949.468	951.492
9715	a1	17	LOADING	951.492	972.419
9716	a1	17	BUSY	972.419	1238.721
9717	a1	17	UNLOADING	1238.721	1280.752
9718	a1	17	TRANSPORTING	1280.752	1282.944
9719	a1	17	IDLE	1282.944	3396.342
9720	b1	17	IDLE	0	24
9721	b1	17	LOADING	24	45.462
9722	b1	17	BUSY	45.462	279.689
9723	b1	17	UNLOADING	279.689	323.448
9724	b1	17	TRANSPORTING	323.448	325.507
9725	b1	17	LOADING	325.507	345.82
9726	b1	17	BUSY	345.82	579.33
9727	b1	17	UNLOADING	579.33	622.306
9728	b1	17	TRANSPORTING	622.306	624.347
9729	b1	17	IDLE	624.347	638.928
9730	b1	17	LOADING	638.928	659.284
9731	b1	17	BUSY	659.284	939.117
9732	b1	17	UNLOADING	939.117	980.05
9733	b1	17	TRANSPORTING	980.05	982.074
9734	b1	17	LOADING	982.074	1003
9735	b1	17	BUSY	1003	1269.302
9736	b1	17	UNLOADING	1269.302	1311.333
9737	b1	17	TRANSPORTING	1311.333	1313.525
9738	b1	17	IDLE	1313.525	3396.342
9739	c1	17	IDLE	0	309.507
9740	c1	17	LOADING	309.507	325.603
9741	c1	17	BUSY	325.603	356.833
9742	c1	17	UNLOADING	356.833	372.145
9743	c1	17	TRANSPORTING	372.145	374.212
9744	c1	17	IDLE	374.212	474.715
9745	c1	17	LOADING	474.715	491.167
9746	c1	17	BUSY	491.167	521.185
9747	c1	17	UNLOADING	521.185	537.631
9748	c1	17	TRANSPORTING	537.631	539.819
9749	c1	17	IDLE	539.819	572.031
9750	c1	17	LOADING	572.031	588.452
9751	c1	17	BUSY	588.452	621.263
9752	c1	17	UNLOADING	621.263	636.859
9753	c1	17	TRANSPORTING	636.859	638.928
9754	c1	17	LOADING	638.928	654.369
9755	c1	17	BUSY	654.369	685.889
9756	c1	17	UNLOADING	685.889	701.063
9757	c1	17	TRANSPORTING	701.063	703.217
9758	c1	17	IDLE	703.217	768.874
9759	c1	17	LOADING	768.874	784.864
9760	c1	17	BUSY	784.864	815.334
9761	c1	17	UNLOADING	815.334	830.902
9762	c1	17	TRANSPORTING	830.902	832.929
9763	c1	17	IDLE	832.929	860.316
9764	c1	17	LOADING	860.316	876.358
9765	c1	17	BUSY	876.358	908.774
9766	c1	17	UNLOADING	908.774	923.781
9767	c1	17	TRANSPORTING	923.781	925.886
9768	c1	17	IDLE	925.886	3396.342
9769	d1	17	IDLE	0	325.507
9770	d1	17	LOADING	325.507	341.603
9771	d1	17	BUSY	341.603	372.833
9772	d1	17	UNLOADING	372.833	388.145
9773	d1	17	TRANSPORTING	388.145	390.212
9774	d1	17	IDLE	390.212	608.347
9775	d1	17	LOADING	608.347	624.798
9776	d1	17	BUSY	624.798	654.817
9777	d1	17	UNLOADING	654.817	671.262
9778	d1	17	TRANSPORTING	671.262	673.45
9779	d1	17	IDLE	673.45	3396.342
9780	e1	17	IDLE	0	374.212
9781	e1	17	SETUP	374.212	386.704
9782	e1	17	LOADING	386.704	396.911
9783	e1	17	BUSY	396.911	453.741
9784	e1	17	UNLOADING	453.741	464.709
9785	e1	17	TRANSPORTING	464.709	474.715
9786	e1	17	SETUP	474.715	480.185
9787	e1	17	LOADING	480.185	491.132
9788	e1	17	BUSY	491.132	551.286
9789	e1	17	UNLOADING	551.286	561.683
9790	e1	17	TRANSPORTING	561.683	572.031
9791	e1	17	IDLE	572.031	673.45
9792	e1	17	LOADING	673.45	683.744
9793	e1	17	BUSY	683.744	741.53
9794	e1	17	UNLOADING	741.53	751.646
9795	e1	17	TRANSPORTING	751.646	762.417
9796	e1	17	LOADING	762.417	773.076
9797	e1	17	BUSY	773.076	828.939
9798	e1	17	UNLOADING	828.939	839.317
9799	e1	17	TRANSPORTING	839.317	849.457
9800	e1	17	IDLE	849.457	951.492
9801	e1	17	SETUP	951.492	964.459
9802	e1	17	LOADING	964.459	974.464
9803	e1	17	BUSY	974.464	984.987
9804	e1	17	UNLOADING	984.987	995.731
9805	e1	17	TRANSPORTING	995.731	1005.873
9806	e1	17	LOADING	1005.873	1016.354
9807	e1	17	BUSY	1016.354	1026.899
9808	e1	17	UNLOADING	1026.899	1037.476
9809	e1	17	TRANSPORTING	1037.476	1047.681
9810	e1	17	IDLE	1047.681	1282.944
9811	e1	17	SETUP	1282.944	1288.036
9812	e1	17	LOADING	1288.036	1298.047
9813	e1	17	BUSY	1298.047	1308.208
9814	e1	17	UNLOADING	1308.208	1318.386
9815	e1	17	TRANSPORTING	1318.386	1328.927
9816	e1	17	LOADING	1328.927	1339.9
9817	e1	17	BUSY	1339.9	1350.146
9818	e1	17	UNLOADING	1350.146	1360.54
9819	e1	17	TRANSPORTING	1360.54	1370.758
9820	e1	17	IDLE	1370.758	3396.342
9821	f1	17	IDLE	0	374.212
9822	f1	17	SETUP	374.212	386.704
9823	f1	17	LOADING	386.704	396.911
9824	f1	17	BUSY	396.911	453.741
9825	f1	17	UNLOADING	453.741	464.709
9826	f1	17	TRANSPORTING	464.709	474.715
9827	f1	17	SETUP	474.715	480.185
9828	f1	17	LOADING	480.185	491.132
9829	f1	17	BUSY	491.132	551.286
9830	f1	17	UNLOADING	551.286	561.683
9831	f1	17	TRANSPORTING	561.683	572.031
9832	f1	17	IDLE	572.031	673.45
9833	f1	17	SETUP	673.45	678.704
9834	f1	17	LOADING	678.704	688.82
9835	f1	17	BUSY	688.82	748.057
9836	f1	17	UNLOADING	748.057	758.717
9837	f1	17	TRANSPORTING	758.717	768.874
9838	f1	17	LOADING	768.874	779.252
9839	f1	17	BUSY	779.252	835.021
9840	f1	17	UNLOADING	835.021	845.716
9841	f1	17	TRANSPORTING	845.716	856.521
9842	f1	17	IDLE	856.521	951.492
9843	f1	17	SETUP	951.492	962.015
9844	f1	17	LOADING	962.015	972.759
9845	f1	17	BUSY	972.759	982.901
9846	f1	17	UNLOADING	982.901	993.383
9847	f1	17	TRANSPORTING	993.383	1003.928
9848	f1	17	LOADING	1003.928	1014.505
9849	f1	17	BUSY	1014.505	1024.71
9850	f1	17	UNLOADING	1024.71	1035.333
9851	f1	17	TRANSPORTING	1035.333	1045.518
9852	f1	17	IDLE	1045.518	1282.944
9853	f1	17	SETUP	1282.944	1288.025
9854	f1	17	LOADING	1288.025	1298.203
9855	f1	17	BUSY	1298.203	1308.743
9856	f1	17	UNLOADING	1308.743	1319.717
9857	f1	17	TRANSPORTING	1319.717	1329.962
9858	f1	17	SETUP	1329.962	1335.071
9859	f1	17	LOADING	1335.071	1345.503
9860	f1	17	BUSY	1345.503	1355.736
9861	f1	17	UNLOADING	1355.736	1366.626
9862	f1	17	TRANSPORTING	1366.626	1376.664
9863	f1	17	IDLE	1376.664	3396.342
9864	g1	17	IDLE	0	374.212
9865	g1	17	SETUP	374.212	386.704
9866	g1	17	LOADING	386.704	396.911
9867	g1	17	BUSY	396.911	453.741
9868	g1	17	UNLOADING	453.741	464.709
9869	g1	17	TRANSPORTING	464.709	474.715
9870	g1	17	LOADING	474.715	485.679
9871	g1	17	BUSY	485.679	545.848
9872	g1	17	UNLOADING	545.848	556.795
9873	g1	17	TRANSPORTING	556.795	567.732
9874	g1	17	IDLE	567.732	673.45
9875	g1	17	SETUP	673.45	678.624
9876	g1	17	LOADING	678.624	688.918
9877	g1	17	BUSY	688.918	746.704
9878	g1	17	UNLOADING	746.704	756.82
9879	g1	17	TRANSPORTING	756.82	767.59
9880	g1	17	SETUP	767.59	772.669
9881	g1	17	LOADING	772.669	783.047
9882	g1	17	BUSY	783.047	838.816
9883	g1	17	UNLOADING	838.816	849.511
9884	g1	17	TRANSPORTING	849.511	860.316
9885	g1	17	IDLE	860.316	951.492
9886	g1	17	SETUP	951.492	962.015
9887	g1	17	LOADING	962.015	972.759
9888	g1	17	BUSY	972.759	982.901
9889	g1	17	UNLOADING	982.901	993.383
9890	g1	17	TRANSPORTING	993.383	1003.928
9891	g1	17	LOADING	1003.928	1014.505
9892	g1	17	BUSY	1014.505	1024.71
9893	g1	17	UNLOADING	1024.71	1035.333
9894	g1	17	TRANSPORTING	1035.333	1045.518
9895	g1	17	IDLE	1045.518	1282.944
9896	g1	17	LOADING	1282.944	1292.955
9897	g1	17	BUSY	1292.955	1303.116
9898	g1	17	UNLOADING	1303.116	1313.294
9899	g1	17	TRANSPORTING	1313.294	1323.834
9900	g1	17	LOADING	1323.834	1334.808
9901	g1	17	BUSY	1334.808	1345.053
9902	g1	17	UNLOADING	1345.053	1355.448
9903	g1	17	TRANSPORTING	1355.448	1365.666
9904	g1	17	IDLE	1365.666	3396.342
9905	a2	17	IDLE	0	1005.873
9906	a2	17	LOADING	1005.873	1027.334
9907	a2	17	BUSY	1027.334	1261.561
9908	a2	17	UNLOADING	1261.561	1305.321
9909	a2	17	TRANSPORTING	1305.321	1307.38
9910	a2	17	IDLE	1307.38	1329.962
9911	a2	17	LOADING	1329.962	1350.276
9912	a2	17	BUSY	1350.276	1583.785
9913	a2	17	UNLOADING	1583.785	1626.761
9914	a2	17	TRANSPORTING	1626.761	1628.802
9915	a2	17	IDLE	1628.802	1735.389
9916	a2	17	LOADING	1735.389	1755.745
9917	a2	17	BUSY	1755.745	2035.578
9918	a2	17	UNLOADING	2035.578	2076.51
9919	a2	17	TRANSPORTING	2076.51	2078.534
9920	a2	17	IDLE	2078.534	2453.345
9921	a2	17	LOADING	2453.345	2474.272
9922	a2	17	BUSY	2474.272	2740.574
9923	a2	17	UNLOADING	2740.574	2782.604
9924	a2	17	TRANSPORTING	2782.604	2784.797
9925	a2	17	IDLE	2784.797	2914.837
9926	a2	17	LOADING	2914.837	2936.013
9927	a2	17	BUSY	2936.013	3208.838
9928	a2	17	UNLOADING	3208.838	3252.77
9929	a2	17	TRANSPORTING	3252.77	3254.772
9930	a2	17	IDLE	3254.772	3396.342
9931	b2	17	IDLE	0	1047.681
9932	b2	17	LOADING	1047.681	1069.143
9933	b2	17	BUSY	1069.143	1303.37
9934	b2	17	UNLOADING	1303.37	1347.129
9935	b2	17	TRANSPORTING	1347.129	1349.188
9936	b2	17	IDLE	1349.188	1376.664
9937	b2	17	LOADING	1376.664	1396.978
9938	b2	17	BUSY	1396.978	1630.487
9939	b2	17	UNLOADING	1630.487	1673.463
9940	b2	17	TRANSPORTING	1673.463	1675.504
9941	b2	17	IDLE	1675.504	2014.189
9942	b2	17	LOADING	2014.189	2034.545
9943	b2	17	BUSY	2034.545	2314.378
9944	b2	17	UNLOADING	2314.378	2355.311
9945	b2	17	TRANSPORTING	2355.311	2357.335
9946	b2	17	IDLE	2357.335	3396.342
9947	c2	17	IDLE	0	1307.38
9948	c2	17	LOADING	1307.38	1323.476
9949	c2	17	BUSY	1323.476	1354.706
9950	c2	17	UNLOADING	1354.706	1370.018
9951	c2	17	TRANSPORTING	1370.018	1372.084
9952	c2	17	IDLE	1372.084	1628.802
9953	c2	17	LOADING	1628.802	1645.254
9954	c2	17	BUSY	1645.254	1675.272
9955	c2	17	UNLOADING	1675.272	1691.718
9956	c2	17	TRANSPORTING	1691.718	1693.906
9957	c2	17	LOADING	1693.906	1710.327
9958	c2	17	BUSY	1710.327	1743.138
9959	c2	17	UNLOADING	1743.138	1758.734
9960	c2	17	TRANSPORTING	1758.734	1760.803
9961	c2	17	IDLE	1760.803	1949.901
9962	c2	17	LOADING	1949.901	1965.342
9963	c2	17	BUSY	1965.342	1996.861
9964	c2	17	UNLOADING	1996.861	2012.035
9965	c2	17	TRANSPORTING	2012.035	2014.189
9966	c2	17	IDLE	2014.189	2389.29
9967	c2	17	LOADING	2389.29	2405.28
9968	c2	17	BUSY	2405.28	2435.75
9969	c2	17	UNLOADING	2435.75	2451.317
9970	c2	17	TRANSPORTING	2451.317	2453.345
9971	c2	17	IDLE	2453.345	2849.267
9972	c2	17	LOADING	2849.267	2865.31
9973	c2	17	BUSY	2865.31	2897.725
9974	c2	17	UNLOADING	2897.725	2912.733
9975	c2	17	TRANSPORTING	2912.733	2914.837
9976	c2	17	IDLE	2914.837	3396.342
9977	d2	17	IDLE	0	1349.188
9978	d2	17	LOADING	1349.188	1365.284
9979	d2	17	BUSY	1365.284	1396.514
9980	d2	17	UNLOADING	1396.514	1411.826
9981	d2	17	TRANSPORTING	1411.826	1413.893
9982	d2	17	IDLE	1413.893	1670.285
9983	d2	17	LOADING	1670.285	1686.737
9984	d2	17	BUSY	1686.737	1716.755
9985	d2	17	UNLOADING	1716.755	1733.201
9986	d2	17	TRANSPORTING	1733.201	1735.389
9987	d2	17	IDLE	1735.389	3396.342
9988	e2	17	IDLE	0	1372.084
9989	e2	17	SETUP	1372.084	1384.576
9990	e2	17	LOADING	1384.576	1394.784
9991	e2	17	BUSY	1394.784	1451.614
9992	e2	17	UNLOADING	1451.614	1462.582
9993	e2	17	TRANSPORTING	1462.582	1472.588
9994	e2	17	SETUP	1472.588	1485.08
9995	e2	17	LOADING	1485.08	1496.02
9996	e2	17	BUSY	1496.02	1556.229
9997	e2	17	UNLOADING	1556.229	1567.166
9998	e2	17	TRANSPORTING	1567.166	1577.564
9999	e2	17	SETUP	1577.564	1582.711
10000	e2	17	LOADING	1582.711	1593.217
10001	e2	17	BUSY	1593.217	1648.855
10002	e2	17	UNLOADING	1648.855	1659.626
10003	e2	17	TRANSPORTING	1659.626	1670.285
10004	e2	17	SETUP	1670.285	1675.475
10005	e2	17	LOADING	1675.475	1685.614
10006	e2	17	BUSY	1685.614	1744.436
10007	e2	17	UNLOADING	1744.436	1755.242
10008	e2	17	TRANSPORTING	1755.242	1765.247
10009	e2	17	SETUP	1765.247	1770.436
10010	e2	17	LOADING	1770.436	1781.18
10011	e2	17	BUSY	1781.18	1836.961
10012	e2	17	UNLOADING	1836.961	1847.443
10013	e2	17	TRANSPORTING	1847.443	1857.987
10014	e2	17	SETUP	1857.987	1863.09
10015	e2	17	LOADING	1863.09	1873.713
10016	e2	17	BUSY	1873.713	1929.729
10017	e2	17	UNLOADING	1929.729	1939.74
10018	e2	17	TRANSPORTING	1939.74	1949.901
10019	e2	17	SETUP	1949.901	1955.171
10020	e2	17	LOADING	1955.171	1966.145
10021	e2	17	BUSY	1966.145	2022.495
10022	e2	17	UNLOADING	2022.495	2032.889
10023	e2	17	TRANSPORTING	2032.889	2043.107
10024	e2	17	SETUP	2043.107	2048.377
10025	e2	17	LOADING	2048.377	2058.61
10026	e2	17	BUSY	2058.61	2118.505
10027	e2	17	UNLOADING	2118.505	2128.543
10028	e2	17	TRANSPORTING	2128.543	2139.135
10029	e2	17	SETUP	2139.135	2149.255
10030	e2	17	LOADING	2149.255	2159.908
10031	e2	17	BUSY	2159.908	2170.892
10032	e2	17	UNLOADING	2170.892	2181.099
10033	e2	17	TRANSPORTING	2181.099	2191.473
10034	e2	17	SETUP	2191.473	2201.593
10035	e2	17	LOADING	2201.593	2211.927
10036	e2	17	BUSY	2211.927	2222.37
10037	e2	17	UNLOADING	2222.37	2232.874
10038	e2	17	TRANSPORTING	2232.874	2243.873
10039	e2	17	SETUP	2243.873	2249.328
10040	e2	17	LOADING	2249.328	2259.835
10041	e2	17	BUSY	2259.835	2270.327
10042	e2	17	UNLOADING	2270.327	2280.756
10043	e2	17	TRANSPORTING	2280.756	2291.064
10044	e2	17	SETUP	2291.064	2302.026
10045	e2	17	LOADING	2302.026	2312.236
10046	e2	17	BUSY	2312.236	2368.185
10047	e2	17	UNLOADING	2368.185	2378.734
10048	e2	17	TRANSPORTING	2378.734	2389.29
10049	e2	17	SETUP	2389.29	2402.237
10050	e2	17	LOADING	2402.237	2412.936
10051	e2	17	BUSY	2412.936	2423.14
10052	e2	17	UNLOADING	2423.14	2433.395
10053	e2	17	TRANSPORTING	2433.395	2444.173
10054	e2	17	SETUP	2444.173	2457.12
10055	e2	17	LOADING	2457.12	2468.103
10056	e2	17	BUSY	2468.103	2478.907
10057	e2	17	UNLOADING	2478.907	2489.743
10058	e2	17	TRANSPORTING	2489.743	2499.906
10059	e2	17	SETUP	2499.906	2504.911
10060	e2	17	LOADING	2504.911	2515.542
10061	e2	17	BUSY	2515.542	2525.75
10062	e2	17	UNLOADING	2525.75	2536.63
10063	e2	17	TRANSPORTING	2536.63	2547.337
10064	e2	17	SETUP	2547.337	2559.949
10065	e2	17	LOADING	2559.949	2570.936
10066	e2	17	BUSY	2570.936	2626.779
10067	e2	17	UNLOADING	2626.779	2637.489
10068	e2	17	TRANSPORTING	2637.489	2648.313
10069	e2	17	SETUP	2648.313	2660.925
10070	e2	17	LOADING	2660.925	2671.542
10071	e2	17	BUSY	2671.542	2729.192
10072	e2	17	UNLOADING	2729.192	2739.292
10073	e2	17	TRANSPORTING	2739.292	2749.909
10074	e2	17	SETUP	2749.909	2762.52
10075	e2	17	LOADING	2762.52	2773.112
10076	e2	17	BUSY	2773.112	2828.513
10077	e2	17	UNLOADING	2828.513	2838.587
10078	e2	17	TRANSPORTING	2838.587	2849.267
10079	e2	17	SETUP	2849.267	2859.871
10080	e2	17	LOADING	2859.871	2870.721
10081	e2	17	BUSY	2870.721	2881.075
10082	e2	17	UNLOADING	2881.075	2891.673
10083	e2	17	TRANSPORTING	2891.673	2901.965
10084	e2	17	SETUP	2901.965	2912.569
10085	e2	17	LOADING	2912.569	2923.314
10086	e2	17	BUSY	2923.314	2933.737
10087	e2	17	UNLOADING	2933.737	2944.113
10088	e2	17	TRANSPORTING	2944.113	2954.384
10089	e2	17	SETUP	2954.384	2959.827
10090	e2	17	LOADING	2959.827	2969.871
10091	e2	17	BUSY	2969.871	2980.329
10092	e2	17	UNLOADING	2980.329	2991.191
10093	e2	17	TRANSPORTING	2991.191	3002.093
10094	e2	17	IDLE	3002.093	3254.772
10095	e2	17	SETUP	3254.772	3260.154
10096	e2	17	LOADING	3260.154	3270.582
10097	e2	17	BUSY	3270.582	3281.581
10098	e2	17	UNLOADING	3281.581	3291.643
10099	e2	17	TRANSPORTING	3291.643	3302.229
10100	e2	17	SETUP	3302.229	3307.611
10101	e2	17	LOADING	3307.611	3318.273
10102	e2	17	BUSY	3318.273	3329.18
10103	e2	17	UNLOADING	3329.18	3339.427
10104	e2	17	TRANSPORTING	3339.427	3349.675
10105	e2	17	SETUP	3349.675	3355.057
10106	e2	17	LOADING	3355.057	3365.395
10107	e2	17	BUSY	3365.395	3376.002
10108	e2	17	UNLOADING	3376.002	3386.318
10109	e2	17	TRANSPORTING	3386.318	3396.342
10110	a1	18	IDLE	0	8
10111	a1	18	LOADING	8	29.462
10112	a1	18	BUSY	29.462	263.689
10113	a1	18	UNLOADING	263.689	307.448
10114	a1	18	TRANSPORTING	307.448	309.507
10115	a1	18	LOADING	309.507	329.82
10116	a1	18	BUSY	329.82	563.33
10117	a1	18	UNLOADING	563.33	606.306
10118	a1	18	TRANSPORTING	606.306	608.347
10119	a1	18	LOADING	608.347	628.703
10120	a1	18	BUSY	628.703	865.862
10121	a1	18	UNLOADING	865.862	906.794
10122	a1	18	TRANSPORTING	906.794	908.818
10123	a1	18	LOADING	908.818	929.745
10124	a1	18	BUSY	929.745	1196.047
10125	a1	18	UNLOADING	1196.047	1238.078
10126	a1	18	TRANSPORTING	1238.078	1240.27
10127	a1	18	LOADING	1240.27	1261.446
10128	a1	18	BUSY	1261.446	1534.27
10129	a1	18	UNLOADING	1534.27	1578.203
10130	a1	18	TRANSPORTING	1578.203	1580.205
10131	a1	18	LOADING	1580.205	1601.651
10132	a1	18	BUSY	1601.651	1881.822
10133	a1	18	UNLOADING	1881.822	1924.29
10134	a1	18	TRANSPORTING	1924.29	1926.409
10135	a1	18	IDLE	1926.409	4549.307
10136	b1	18	IDLE	0	24
10137	b1	18	LOADING	24	45.462
10138	b1	18	BUSY	45.462	279.689
10139	b1	18	UNLOADING	279.689	323.448
10140	b1	18	TRANSPORTING	323.448	325.507
10141	b1	18	LOADING	325.507	345.82
10142	b1	18	BUSY	345.82	579.33
10143	b1	18	UNLOADING	579.33	622.306
10144	b1	18	TRANSPORTING	622.306	624.347
10145	b1	18	LOADING	624.347	644.703
10146	b1	18	BUSY	644.703	881.862
10147	b1	18	UNLOADING	881.862	922.794
10148	b1	18	TRANSPORTING	922.794	924.818
10149	b1	18	LOADING	924.818	945.745
10150	b1	18	BUSY	945.745	1212.047
10151	b1	18	UNLOADING	1212.047	1254.078
10152	b1	18	TRANSPORTING	1254.078	1256.27
10153	b1	18	LOADING	1256.27	1277.446
10154	b1	18	BUSY	1277.446	1550.27
10155	b1	18	UNLOADING	1550.27	1594.203
10156	b1	18	TRANSPORTING	1594.203	1596.205
10157	b1	18	LOADING	1596.205	1617.651
10158	b1	18	BUSY	1617.651	1897.822
10159	b1	18	UNLOADING	1897.822	1940.29
10160	b1	18	TRANSPORTING	1940.29	1942.409
10161	b1	18	IDLE	1942.409	4549.307
10162	c1	18	IDLE	0	309.507
10163	c1	18	LOADING	309.507	325.603
10164	c1	18	BUSY	325.603	356.833
10165	c1	18	UNLOADING	356.833	372.145
10166	c1	18	TRANSPORTING	372.145	374.212
10167	c1	18	IDLE	374.212	474.715
10168	c1	18	LOADING	474.715	491.167
10169	c1	18	BUSY	491.167	521.185
10170	c1	18	UNLOADING	521.185	537.631
10171	c1	18	TRANSPORTING	537.631	539.819
10172	c1	18	IDLE	539.819	572.031
10173	c1	18	LOADING	572.031	588.452
10174	c1	18	BUSY	588.452	621.263
10175	c1	18	UNLOADING	621.263	636.859
10176	c1	18	TRANSPORTING	636.859	638.928
10177	c1	18	LOADING	638.928	654.369
10178	c1	18	BUSY	654.369	685.889
10179	c1	18	UNLOADING	685.889	701.063
10180	c1	18	TRANSPORTING	701.063	703.217
10181	c1	18	IDLE	703.217	767.59
10182	c1	18	LOADING	767.59	783.58
10183	c1	18	BUSY	783.58	814.05
10184	c1	18	UNLOADING	814.05	829.618
10185	c1	18	TRANSPORTING	829.618	831.646
10186	c1	18	IDLE	831.646	854.63
10187	c1	18	LOADING	854.63	870.673
10188	c1	18	BUSY	870.673	903.088
10189	c1	18	UNLOADING	903.088	918.096
10190	c1	18	TRANSPORTING	918.096	920.201
10191	c1	18	IDLE	920.201	924.818
10192	c1	18	LOADING	924.818	940.934
10193	c1	18	BUSY	940.934	971.36
10194	c1	18	UNLOADING	971.36	987.083
10195	c1	18	TRANSPORTING	987.083	989.192
10196	c1	18	IDLE	989.192	1071.437
10197	c1	18	LOADING	1071.437	1087.303
10198	c1	18	BUSY	1087.303	1117.918
10199	c1	18	UNLOADING	1117.918	1133.853
10200	c1	18	TRANSPORTING	1133.853	1135.89
10201	c1	18	IDLE	1135.89	1162.671
10202	c1	18	LOADING	1162.671	1177.687
10203	c1	18	BUSY	1177.687	1208.17
10204	c1	18	UNLOADING	1208.17	1223.437
10205	c1	18	TRANSPORTING	1223.437	1225.545
10206	c1	18	IDLE	1225.545	4549.307
10207	d1	18	IDLE	0	325.507
10208	d1	18	LOADING	325.507	341.603
10209	d1	18	BUSY	341.603	372.833
10210	d1	18	UNLOADING	372.833	388.145
10211	d1	18	TRANSPORTING	388.145	390.212
10212	d1	18	IDLE	390.212	608.347
10213	d1	18	LOADING	608.347	624.798
10214	d1	18	BUSY	624.798	654.817
10215	d1	18	UNLOADING	654.817	671.262
10216	d1	18	TRANSPORTING	671.262	673.45
10217	d1	18	IDLE	673.45	908.818
10218	d1	18	LOADING	908.818	925.239
10219	d1	18	BUSY	925.239	958.05
10220	d1	18	UNLOADING	958.05	973.646
10221	d1	18	TRANSPORTING	973.646	975.716
10222	d1	18	IDLE	975.716	4549.307
10223	e1	18	IDLE	0	374.212
10224	e1	18	SETUP	374.212	386.704
10225	e1	18	LOADING	386.704	396.911
10226	e1	18	BUSY	396.911	453.741
10227	e1	18	UNLOADING	453.741	464.709
10228	e1	18	TRANSPORTING	464.709	474.715
10229	e1	18	LOADING	474.715	485.679
10230	e1	18	BUSY	485.679	545.848
10231	e1	18	UNLOADING	545.848	556.795
10232	e1	18	TRANSPORTING	556.795	567.732
10233	e1	18	IDLE	567.732	673.45
10234	e1	18	SETUP	673.45	678.624
10235	e1	18	LOADING	678.624	688.918
10236	e1	18	BUSY	688.918	746.704
10237	e1	18	UNLOADING	746.704	756.82
10238	e1	18	TRANSPORTING	756.82	767.59
10239	e1	18	LOADING	767.59	778.25
10240	e1	18	BUSY	778.25	834.112
10241	e1	18	UNLOADING	834.112	844.491
10242	e1	18	TRANSPORTING	844.491	854.63
10243	e1	18	IDLE	854.63	975.716
10244	e1	18	LOADING	975.716	986.411
10245	e1	18	BUSY	986.411	1045.839
10246	e1	18	UNLOADING	1045.839	1055.844
10247	e1	18	TRANSPORTING	1055.844	1066.368
10248	e1	18	SETUP	1066.368	1071.439
10249	e1	18	LOADING	1071.439	1081.92
10250	e1	18	BUSY	1081.92	1139.915
10251	e1	18	UNLOADING	1139.915	1150.492
10252	e1	18	TRANSPORTING	1150.492	1160.697
10253	e1	18	IDLE	1160.697	1240.27
10254	e1	18	SETUP	1240.27	1250.455
10255	e1	18	LOADING	1250.455	1260.466
10256	e1	18	BUSY	1260.466	1270.627
10257	e1	18	UNLOADING	1270.627	1280.805
10258	e1	18	TRANSPORTING	1280.805	1291.345
10259	e1	18	SETUP	1291.345	1296.468
10260	e1	18	LOADING	1296.468	1306.862
10261	e1	18	BUSY	1306.862	1317.08
10262	e1	18	UNLOADING	1317.08	1327.512
10263	e1	18	TRANSPORTING	1327.512	1337.745
10264	e1	18	IDLE	1337.745	1580.205
10265	e1	18	LOADING	1580.205	1591.095
10266	e1	18	BUSY	1591.095	1601.133
10267	e1	18	UNLOADING	1601.133	1611.725
10268	e1	18	TRANSPORTING	1611.725	1622.38
10269	e1	18	SETUP	1622.38	1627.707
10270	e1	18	LOADING	1627.707	1638.691
10271	e1	18	BUSY	1638.691	1648.898
10272	e1	18	UNLOADING	1648.898	1659.272
10273	e1	18	TRANSPORTING	1659.272	1669.736
10274	e1	18	IDLE	1669.736	1926.409
10275	e1	18	SETUP	1926.409	1931.63
10276	e1	18	LOADING	1931.63	1942.134
10277	e1	18	BUSY	1942.134	1953.133
10278	e1	18	UNLOADING	1953.133	1963.764
10279	e1	18	TRANSPORTING	1963.764	1974.673
10280	e1	18	SETUP	1974.673	1979.919
10281	e1	18	LOADING	1979.919	1990.348
10282	e1	18	BUSY	1990.348	2000.656
10283	e1	18	UNLOADING	2000.656	2011.373
10284	e1	18	TRANSPORTING	2011.373	2022.336
10285	e1	18	IDLE	2022.336	4549.307
10286	f1	18	IDLE	0	374.212
10287	f1	18	SETUP	374.212	386.704
10288	f1	18	LOADING	386.704	396.911
10289	f1	18	BUSY	396.911	453.741
10290	f1	18	UNLOADING	453.741	464.709
10291	f1	18	TRANSPORTING	464.709	474.715
10292	f1	18	LOADING	474.715	485.679
10293	f1	18	BUSY	485.679	545.848
10294	f1	18	UNLOADING	545.848	556.795
10295	f1	18	TRANSPORTING	556.795	567.732
10296	f1	18	IDLE	567.732	673.45
10297	f1	18	LOADING	673.45	683.847
10298	f1	18	BUSY	683.847	740.759
10299	f1	18	UNLOADING	740.759	751.053
10300	f1	18	TRANSPORTING	751.053	761.559
10301	f1	18	LOADING	761.559	771.675
10302	f1	18	BUSY	771.675	830.913
10303	f1	18	UNLOADING	830.913	841.573
10304	f1	18	TRANSPORTING	841.573	851.73
10305	f1	18	IDLE	851.73	975.716
10306	f1	18	SETUP	975.716	980.786
10307	f1	18	LOADING	980.786	991.481
10308	f1	18	BUSY	991.481	1050.909
10309	f1	18	UNLOADING	1050.909	1060.914
10310	f1	18	TRANSPORTING	1060.914	1071.437
10311	f1	18	LOADING	1071.437	1082.181
10312	f1	18	BUSY	1082.181	1137.963
10313	f1	18	UNLOADING	1137.963	1148.444
10314	f1	18	TRANSPORTING	1148.444	1158.989
10315	f1	18	IDLE	1158.989	1240.27
10316	f1	18	SETUP	1240.27	1250.475
10317	f1	18	LOADING	1250.475	1261.098
10318	f1	18	BUSY	1261.098	1271.283
10319	f1	18	UNLOADING	1271.283	1281.294
10320	f1	18	TRANSPORTING	1281.294	1291.455
10321	f1	18	SETUP	1291.455	1296.725
10322	f1	18	LOADING	1296.725	1307.699
10323	f1	18	BUSY	1307.699	1317.944
10324	f1	18	UNLOADING	1317.944	1328.339
10325	f1	18	TRANSPORTING	1328.339	1338.556
10326	f1	18	IDLE	1338.556	1580.205
10327	f1	18	LOADING	1580.205	1590.637
10328	f1	18	BUSY	1590.637	1600.87
10329	f1	18	UNLOADING	1600.87	1611.76
10330	f1	18	TRANSPORTING	1611.76	1621.798
10331	f1	18	SETUP	1621.798	1627.126
10332	f1	18	LOADING	1627.126	1637.245
10333	f1	18	BUSY	1637.245	1647.898
10334	f1	18	UNLOADING	1647.898	1658.882
10335	f1	18	TRANSPORTING	1658.882	1669.089
10336	f1	18	IDLE	1669.089	1926.409
10337	f1	18	SETUP	1926.409	1931.64
10338	f1	18	LOADING	1931.64	1941.974
10339	f1	18	BUSY	1941.974	1952.417
10340	f1	18	UNLOADING	1952.417	1962.921
10341	f1	18	TRANSPORTING	1962.921	1973.92
10342	f1	18	SETUP	1973.92	1979.375
10343	f1	18	LOADING	1979.375	1989.883
10344	f1	18	BUSY	1989.883	2000.374
10345	f1	18	UNLOADING	2000.374	2010.803
10346	f1	18	TRANSPORTING	2010.803	2021.111
10347	f1	18	IDLE	2021.111	4549.307
10348	g1	18	IDLE	0	374.212
10349	g1	18	SETUP	374.212	386.704
10350	g1	18	LOADING	386.704	396.911
10351	g1	18	BUSY	396.911	453.741
10352	g1	18	UNLOADING	453.741	464.709
10353	g1	18	TRANSPORTING	464.709	474.715
10354	g1	18	SETUP	474.715	480.185
10355	g1	18	LOADING	480.185	491.132
10356	g1	18	BUSY	491.132	551.286
10357	g1	18	UNLOADING	551.286	561.683
10358	g1	18	TRANSPORTING	561.683	572.031
10359	g1	18	IDLE	572.031	673.45
10360	g1	18	LOADING	673.45	683.744
10361	g1	18	BUSY	683.744	741.53
10362	g1	18	UNLOADING	741.53	751.646
10363	g1	18	TRANSPORTING	751.646	762.417
10364	g1	18	LOADING	762.417	773.076
10365	g1	18	BUSY	773.076	828.939
10366	g1	18	UNLOADING	828.939	839.317
10367	g1	18	TRANSPORTING	839.317	849.457
10368	g1	18	IDLE	849.457	975.716
10369	g1	18	SETUP	975.716	981.118
10370	g1	18	LOADING	981.118	991.123
10371	g1	18	BUSY	991.123	1049.001
10372	g1	18	UNLOADING	1049.001	1059.745
10373	g1	18	TRANSPORTING	1059.745	1069.887
10374	g1	18	SETUP	1069.887	1075.159
10375	g1	18	LOADING	1075.159	1085.736
10376	g1	18	BUSY	1085.736	1141.863
10377	g1	18	UNLOADING	1141.863	1152.486
10378	g1	18	TRANSPORTING	1152.486	1162.671
10379	g1	18	IDLE	1162.671	1240.27
10380	g1	18	SETUP	1240.27	1250.431
10381	g1	18	LOADING	1250.431	1260.609
10382	g1	18	BUSY	1260.609	1271.15
10383	g1	18	UNLOADING	1271.15	1282.124
10384	g1	18	TRANSPORTING	1282.124	1292.369
10385	g1	18	SETUP	1292.369	1297.478
10386	g1	18	LOADING	1297.478	1307.91
10387	g1	18	BUSY	1307.91	1318.143
10388	g1	18	UNLOADING	1318.143	1329.033
10389	g1	18	TRANSPORTING	1329.033	1339.071
10390	g1	18	IDLE	1339.071	1580.205
10391	g1	18	LOADING	1580.205	1590.797
10392	g1	18	BUSY	1590.797	1601.452
10393	g1	18	UNLOADING	1601.452	1611.572
10394	g1	18	TRANSPORTING	1611.572	1622.225
10395	g1	18	SETUP	1622.225	1627.328
10396	g1	18	LOADING	1627.328	1637.703
10397	g1	18	BUSY	1637.703	1648.166
10398	g1	18	UNLOADING	1648.166	1658.499
10399	g1	18	TRANSPORTING	1658.499	1668.943
10400	g1	18	IDLE	1668.943	1926.409
10401	g1	18	SETUP	1926.409	1931.908
10402	g1	18	LOADING	1931.908	1942.538
10403	g1	18	BUSY	1942.538	1953.448
10404	g1	18	UNLOADING	1953.448	1963.956
10405	g1	18	TRANSPORTING	1963.956	1974.447
10406	g1	18	SETUP	1974.447	1979.601
10407	g1	18	LOADING	1979.601	1990.319
10408	g1	18	BUSY	1990.319	2001.281
10409	g1	18	UNLOADING	2001.281	2011.49
10410	g1	18	TRANSPORTING	2011.49	2021.663
10411	g1	18	IDLE	2021.663	4549.307
10412	a2	18	IDLE	0	1292.369
10413	a2	18	LOADING	1292.369	1313.831
10414	a2	18	BUSY	1313.831	1548.058
10415	a2	18	UNLOADING	1548.058	1591.817
10416	a2	18	TRANSPORTING	1591.817	1593.876
10417	a2	18	IDLE	1593.876	1622.38
10418	a2	18	LOADING	1622.38	1642.694
10419	a2	18	BUSY	1642.694	1876.203
10420	a2	18	UNLOADING	1876.203	1919.179
10421	a2	18	TRANSPORTING	1919.179	1921.22
10422	a2	18	IDLE	1921.22	1974.673
10423	a2	18	LOADING	1974.673	1995.029
10424	a2	18	BUSY	1995.029	2232.188
10425	a2	18	UNLOADING	2232.188	2273.121
10426	a2	18	TRANSPORTING	2273.121	2275.145
10427	a2	18	LOADING	2275.145	2296.072
10428	a2	18	BUSY	2296.072	2562.374
10429	a2	18	UNLOADING	2562.374	2604.404
10430	a2	18	TRANSPORTING	2604.404	2606.597
10431	a2	18	LOADING	2606.597	2627.772
10432	a2	18	BUSY	2627.772	2900.597
10433	a2	18	UNLOADING	2900.597	2944.529
10434	a2	18	TRANSPORTING	2944.529	2946.531
10435	a2	18	IDLE	2946.531	3349.527
10436	a2	18	LOADING	3349.527	3370.974
10437	a2	18	BUSY	3370.974	3651.145
10438	a2	18	UNLOADING	3651.145	3693.613
10439	a2	18	TRANSPORTING	3693.613	3695.731
10440	a2	18	IDLE	3695.731	4078.893
10441	a2	18	LOADING	4078.893	4100.101
10442	a2	18	BUSY	4100.101	4364.123
10443	a2	18	UNLOADING	4364.123	4405.816
10444	a2	18	TRANSPORTING	4405.816	4407.825
10445	a2	18	IDLE	4407.825	4549.307
10446	b2	18	IDLE	0	1339.071
10447	b2	18	LOADING	1339.071	1360.533
10448	b2	18	BUSY	1360.533	1594.76
10449	b2	18	UNLOADING	1594.76	1638.519
10450	b2	18	TRANSPORTING	1638.519	1640.578
10451	b2	18	IDLE	1640.578	1669.736
10452	b2	18	LOADING	1669.736	1690.049
10453	b2	18	BUSY	1690.049	1923.559
10454	b2	18	UNLOADING	1923.559	1966.535
10455	b2	18	TRANSPORTING	1966.535	1968.576
10456	b2	18	IDLE	1968.576	2022.336
10457	b2	18	LOADING	2022.336	2042.692
10458	b2	18	BUSY	2042.692	2279.851
10459	b2	18	UNLOADING	2279.851	2320.783
10460	b2	18	TRANSPORTING	2320.783	2322.807
10461	b2	18	LOADING	2322.807	2343.734
10462	b2	18	BUSY	2343.734	2610.036
10463	b2	18	UNLOADING	2610.036	2652.067
10464	b2	18	TRANSPORTING	2652.067	2654.259
10465	b2	18	IDLE	2654.259	3638.555
10466	b2	18	LOADING	3638.555	3659.731
10467	b2	18	BUSY	3659.731	3932.556
10468	b2	18	UNLOADING	3932.556	3976.488
10469	b2	18	TRANSPORTING	3976.488	3978.49
10470	b2	18	IDLE	3978.49	4549.307
10471	c2	18	IDLE	0	1593.876
10472	c2	18	LOADING	1593.876	1609.972
10473	c2	18	BUSY	1609.972	1641.202
10474	c2	18	UNLOADING	1641.202	1656.514
10475	c2	18	TRANSPORTING	1656.514	1658.58
10476	c2	18	IDLE	1658.58	1921.22
10477	c2	18	LOADING	1921.22	1937.672
10478	c2	18	BUSY	1937.672	1967.69
10479	c2	18	UNLOADING	1967.69	1984.136
10480	c2	18	TRANSPORTING	1984.136	1986.324
10481	c2	18	LOADING	1986.324	2002.745
10482	c2	18	BUSY	2002.745	2035.556
10483	c2	18	UNLOADING	2035.556	2051.152
10484	c2	18	TRANSPORTING	2051.152	2053.221
10485	c2	18	IDLE	2053.221	2246.151
10486	c2	18	LOADING	2246.151	2261.592
10487	c2	18	BUSY	2261.592	2293.112
10488	c2	18	UNLOADING	2293.112	2308.286
10489	c2	18	TRANSPORTING	2308.286	2310.44
10490	c2	18	IDLE	2310.44	2322.807
10491	c2	18	LOADING	2322.807	2338.797
10492	c2	18	BUSY	2338.797	2369.267
10493	c2	18	UNLOADING	2369.267	2384.835
10494	c2	18	TRANSPORTING	2384.835	2386.863
10495	c2	18	IDLE	2386.863	2525.369
10496	c2	18	LOADING	2525.369	2541.411
10497	c2	18	BUSY	2541.411	2573.827
10498	c2	18	UNLOADING	2573.827	2588.835
10499	c2	18	TRANSPORTING	2588.835	2590.939
10500	c2	18	IDLE	2590.939	3285.153
10501	c2	18	LOADING	3285.153	3301.269
10502	c2	18	BUSY	3301.269	3331.696
10503	c2	18	UNLOADING	3331.696	3347.418
10504	c2	18	TRANSPORTING	3347.418	3349.527
10505	c2	18	IDLE	3349.527	3574.103
10506	c2	18	LOADING	3574.103	3589.969
10507	c2	18	BUSY	3589.969	3620.583
10508	c2	18	UNLOADING	3620.583	3636.519
10509	c2	18	TRANSPORTING	3636.519	3638.555
10510	c2	18	IDLE	3638.555	4016.018
10511	c2	18	LOADING	4016.018	4031.034
10512	c2	18	BUSY	4031.034	4061.517
10513	c2	18	UNLOADING	4061.517	4076.784
10514	c2	18	TRANSPORTING	4076.784	4078.893
10515	c2	18	IDLE	4078.893	4549.307
10516	d2	18	IDLE	0	1640.578
10517	d2	18	LOADING	1640.578	1656.674
10518	d2	18	BUSY	1656.674	1687.905
10519	d2	18	UNLOADING	1687.905	1703.216
10520	d2	18	TRANSPORTING	1703.216	1705.283
10521	d2	18	IDLE	1705.283	1965.518
10522	d2	18	LOADING	1965.518	1981.97
10523	d2	18	BUSY	1981.97	2011.988
10524	d2	18	UNLOADING	2011.988	2028.434
10525	d2	18	TRANSPORTING	2028.434	2030.622
10526	d2	18	IDLE	2030.622	2275.145
10527	d2	18	LOADING	2275.145	2291.566
10528	d2	18	BUSY	2291.566	2324.377
10529	d2	18	UNLOADING	2324.377	2339.973
10530	d2	18	TRANSPORTING	2339.973	2342.042
10531	d2	18	IDLE	2342.042	4549.307
10532	e2	18	IDLE	0	1658.58
10533	e2	18	SETUP	1658.58	1671.073
10534	e2	18	LOADING	1671.073	1681.28
10535	e2	18	BUSY	1681.28	1738.11
10536	e2	18	UNLOADING	1738.11	1749.078
10537	e2	18	TRANSPORTING	1749.078	1759.084
10538	e2	18	SETUP	1759.084	1771.576
10539	e2	18	LOADING	1771.576	1782.516
10540	e2	18	BUSY	1782.516	1842.726
10541	e2	18	UNLOADING	1842.726	1853.663
10542	e2	18	TRANSPORTING	1853.663	1864.06
10543	e2	18	SETUP	1864.06	1876.552
10544	e2	18	LOADING	1876.552	1886.846
10545	e2	18	BUSY	1886.846	1944.632
10546	e2	18	UNLOADING	1944.632	1954.748
10547	e2	18	TRANSPORTING	1954.748	1965.518
10548	e2	18	SETUP	1965.518	1970.597
10549	e2	18	LOADING	1970.597	1980.975
10550	e2	18	BUSY	1980.975	2036.743
10551	e2	18	UNLOADING	2036.743	2047.438
10552	e2	18	TRANSPORTING	2047.438	2058.244
10553	e2	18	SETUP	2058.244	2063.322
10554	e2	18	LOADING	2063.322	2073.845
10555	e2	18	BUSY	2073.845	2132.937
10556	e2	18	UNLOADING	2132.937	2143.079
10557	e2	18	TRANSPORTING	2143.079	2153.561
10558	e2	18	SETUP	2153.561	2158.639
10559	e2	18	LOADING	2158.639	2169.216
10560	e2	18	BUSY	2169.216	2225.343
10561	e2	18	UNLOADING	2225.343	2235.967
10562	e2	18	TRANSPORTING	2235.967	2246.151
10563	e2	18	SETUP	2246.151	2251.23
10564	e2	18	LOADING	2251.23	2261.391
10565	e2	18	BUSY	2261.391	2317.37
10566	e2	18	UNLOADING	2317.37	2327.911
10567	e2	18	TRANSPORTING	2327.911	2338.884
10568	e2	18	SETUP	2338.884	2343.963
10569	e2	18	LOADING	2343.963	2354.357
10570	e2	18	BUSY	2354.357	2410.554
10571	e2	18	UNLOADING	2410.554	2420.986
10572	e2	18	TRANSPORTING	2420.986	2431.219
10573	e2	18	SETUP	2431.219	2436.298
10574	e2	18	LOADING	2436.298	2446.336
10575	e2	18	BUSY	2446.336	2504.594
10576	e2	18	UNLOADING	2504.594	2515.249
10577	e2	18	TRANSPORTING	2515.249	2525.369
10578	e2	18	SETUP	2525.369	2530.861
10579	e2	18	LOADING	2530.861	2541.068
10580	e2	18	BUSY	2541.068	2598.128
10581	e2	18	UNLOADING	2598.128	2608.592
10582	e2	18	TRANSPORTING	2608.592	2618.925
10583	e2	18	SETUP	2618.925	2629.43
10584	e2	18	LOADING	2629.43	2640.429
10585	e2	18	BUSY	2640.429	2651.059
10586	e2	18	UNLOADING	2651.059	2661.969
10587	e2	18	TRANSPORTING	2661.969	2672.476
10588	e2	18	SETUP	2672.476	2682.98
10589	e2	18	LOADING	2682.98	2693.409
10590	e2	18	BUSY	2693.409	2703.717
10591	e2	18	UNLOADING	2703.717	2714.435
10592	e2	18	TRANSPORTING	2714.435	2725.397
10593	e2	18	SETUP	2725.397	2735.901
10594	e2	18	LOADING	2735.901	2746.074
10595	e2	18	BUSY	2746.074	2756.623
10596	e2	18	UNLOADING	2756.623	2767.178
10597	e2	18	TRANSPORTING	2767.178	2777.766
10598	e2	18	SETUP	2777.766	2783.115
10599	e2	18	LOADING	2783.115	2793.32
10600	e2	18	BUSY	2793.32	2803.575
10601	e2	18	UNLOADING	2803.575	2814.353
10602	e2	18	TRANSPORTING	2814.353	2824.578
10603	e2	18	SETUP	2824.578	2829.927
10604	e2	18	LOADING	2829.927	2840.731
10605	e2	18	BUSY	2840.731	2851.567
10606	e2	18	UNLOADING	2851.567	2861.73
10607	e2	18	TRANSPORTING	2861.73	2872.368
10608	e2	18	SETUP	2872.368	2877.717
10609	e2	18	LOADING	2877.717	2888.349
10610	e2	18	BUSY	2888.349	2898.557
10611	e2	18	UNLOADING	2898.557	2909.437
10612	e2	18	TRANSPORTING	2909.437	2920.144
10613	e2	18	SETUP	2920.144	2932.755
10614	e2	18	LOADING	2932.755	2943.743
10615	e2	18	BUSY	2943.743	2999.585
10616	e2	18	UNLOADING	2999.585	3010.296
10617	e2	18	TRANSPORTING	3010.296	3021.12
10618	e2	18	SETUP	3021.12	3033.86
10619	e2	18	LOADING	3033.86	3044.342
10620	e2	18	BUSY	3044.342	3054.442
10621	e2	18	UNLOADING	3054.442	3065.059
10622	e2	18	TRANSPORTING	3065.059	3075.087
10623	e2	18	SETUP	3075.087	3087.828
10624	e2	18	LOADING	3087.828	3097.901
10625	e2	18	BUSY	3097.901	3107.975
10626	e2	18	UNLOADING	3107.975	3118.655
10627	e2	18	TRANSPORTING	3118.655	3128.935
10628	e2	18	SETUP	3128.935	3141.675
10629	e2	18	LOADING	3141.675	3152.525
10630	e2	18	BUSY	3152.525	3162.878
10631	e2	18	UNLOADING	3162.878	3173.477
10632	e2	18	TRANSPORTING	3173.477	3183.769
10633	e2	18	SETUP	3183.769	3196.662
10634	e2	18	LOADING	3196.662	3207.085
10635	e2	18	BUSY	3207.085	3264.152
10636	e2	18	UNLOADING	3264.152	3274.424
10637	e2	18	TRANSPORTING	3274.424	3285.153
10638	e2	18	SETUP	3285.153	3290.175
10639	e2	18	LOADING	3290.175	3300.633
10640	e2	18	BUSY	3300.633	3360.376
10641	e2	18	UNLOADING	3360.376	3371.278
10642	e2	18	TRANSPORTING	3371.278	3381.341
10643	e2	18	SETUP	3381.341	3386.363
10644	e2	18	LOADING	3386.363	3396.79
10645	e2	18	BUSY	3396.79	3457.286
10646	e2	18	UNLOADING	3457.286	3467.348
10647	e2	18	TRANSPORTING	3467.348	3477.934
10648	e2	18	SETUP	3477.934	3482.956
10649	e2	18	LOADING	3482.956	3493.618
10650	e2	18	BUSY	3493.618	3553.608
10651	e2	18	UNLOADING	3553.608	3563.855
10652	e2	18	TRANSPORTING	3563.855	3574.103
10653	e2	18	SETUP	3574.103	3579.272
10654	e2	18	LOADING	3579.272	3589.879
10655	e2	18	BUSY	3589.879	3646.614
10656	e2	18	UNLOADING	3646.614	3656.639
10657	e2	18	TRANSPORTING	3656.639	3667.09
10658	e2	18	SETUP	3667.09	3672.258
10659	e2	18	LOADING	3672.258	3682.722
10660	e2	18	BUSY	3682.722	3738.697
10661	e2	18	UNLOADING	3738.697	3749.373
10662	e2	18	TRANSPORTING	3749.373	3760.089
10663	e2	18	SETUP	3760.089	3771.018
10664	e2	18	LOADING	3771.018	3781.608
10665	e2	18	BUSY	3781.608	3792.252
10666	e2	18	UNLOADING	3792.252	3802.362
10667	e2	18	TRANSPORTING	3802.362	3813.137
10668	e2	18	SETUP	3813.137	3824.066
10669	e2	18	LOADING	3824.066	3834.947
10670	e2	18	BUSY	3834.947	3845.577
10671	e2	18	UNLOADING	3845.577	3856.506
10672	e2	18	TRANSPORTING	3856.506	3866.703
10673	e2	18	SETUP	3866.703	3877.632
10674	e2	18	LOADING	3877.632	3887.789
10675	e2	18	BUSY	3887.789	3897.832
10676	e2	18	UNLOADING	3897.832	3908.21
10677	e2	18	TRANSPORTING	3908.21	3918.997
10678	e2	18	SETUP	3918.997	3929.107
10679	e2	18	LOADING	3929.107	3939.869
10680	e2	18	BUSY	3939.869	3995.035
10681	e2	18	UNLOADING	3995.035	4005.351
10682	e2	18	TRANSPORTING	4005.351	4016.018
10683	e2	18	SETUP	4016.018	4028.499
10684	e2	18	LOADING	4028.499	4039.243
10685	e2	18	BUSY	4039.243	4049.608
10686	e2	18	UNLOADING	4049.608	4060.372
10687	e2	18	TRANSPORTING	4060.372	4070.694
10688	e2	18	SETUP	4070.694	4083.175
10689	e2	18	LOADING	4083.175	4093.654
10690	e2	18	BUSY	4093.654	4103.785
10691	e2	18	UNLOADING	4103.785	4113.817
10692	e2	18	TRANSPORTING	4113.817	4124.261
10693	e2	18	SETUP	4124.261	4136.742
10694	e2	18	LOADING	4136.742	4147.461
10695	e2	18	BUSY	4147.461	4158.239
10696	e2	18	UNLOADING	4158.239	4168.527
10697	e2	18	TRANSPORTING	4168.527	4179.308
10698	e2	18	IDLE	4179.308	4407.825
10699	e2	18	SETUP	4407.825	4413.323
10700	e2	18	LOADING	4413.323	4423.562
10701	e2	18	BUSY	4423.562	4434.007
10702	e2	18	UNLOADING	4434.007	4444.137
10703	e2	18	TRANSPORTING	4444.137	4454.372
10704	e2	18	SETUP	4454.372	4459.87
10705	e2	18	LOADING	4459.87	4470.442
10706	e2	18	BUSY	4470.442	4480.998
10707	e2	18	UNLOADING	4480.998	4491.249
10708	e2	18	TRANSPORTING	4491.249	4502.169
10709	e2	18	SETUP	4502.169	4507.667
10710	e2	18	LOADING	4507.667	4518.444
10711	e2	18	BUSY	4518.444	4528.687
10712	e2	18	UNLOADING	4528.687	4538.862
10713	e2	18	TRANSPORTING	4538.862	4549.307
\.


--
-- Data for Name: state_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.state_type (state_code, state_status) FROM stdin;
IDLE	idle
SETUP	auxiliary
LOADING	auxiliary
BUSY	productive
UNLOADING	auxiliary
TRANSPORTING	auxiliary
\.


--
-- Data for Name: transducer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.transducer (transducer_id, transducer_name, transducer_type, description, created_at) FROM stdin;
1	tri1	intermediate	Intermediate Resource 1	2026-11-22 21:49:08.215047
2	tri2	intermediate	Intermediate Resource 2	2026-11-22 21:49:08.215047
3	trl1	load	Load Point 1	2026-11-22 21:49:08.215047
4	trl2	load	Load Point 2	2026-11-22 21:49:08.215047
5	trd1	disposition	Disposition Point 1	2026-11-22 21:49:08.215047
6	trd2	disposition	Disposition Point 2	2026-11-22 21:49:08.215047
7	tr	resource	Main Resource	2026-11-22 21:49:08.215047
\.


--
-- Data for Name: transducer_reading; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.transducer_reading (reading_id, run_id, transducer_id, simulation_time, solved_d, solved_c, solved_coo, ariv_c, ariv_coo_2, ariv_d, ariv_coo_4, thruput_coo_2, thruput_c, thruput_d, thruput_coo_4, turn_around_coo_2, turn_around_c, turn_around_d, turn_around_coo_4, phase, sigma, compute_ta_c, compute_ta_d, compute_ta_coo_4, compute_ta_coo_2, compute_thru_c, compute_thru_d, compute_thru_coo_2, compute_thru_coo_4, tl, tn) FROM stdin;
\.


--
-- Data for Name: wafer_lot; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.wafer_lot (lot_id, run_id, lot_code, product_id, release_time) FROM stdin;
1	1	Pb0	2	0
2	1	Pb1	2	12
3	1	Pb2	2	24
4	1	Pb3	2	36
5	1	Pb4	2	48
6	1	Pb5	2	60
7	1	Pb6	2	72
8	1	Pb7	2	84
9	1	Pb8	2	96
10	1	Pb9	2	108
11	1	Pb10	2	120
12	1	Pb11	2	132
13	1	Pb12	2	144
14	1	Pb13	2	156
15	1	Pb14	2	168
16	1	Pb15	2	180
17	1	Pb16	2	192
18	1	Pb17	2	204
19	2	Pb0	2	0
20	2	Pb1	2	12
21	2	Pb2	2	24
22	2	Pb3	2	36
23	2	Pb4	2	48
24	2	Pb5	2	60
25	3	TW0	3	0
26	3	Pb0	2	0
27	3	Pb1	2	12
28	3	TW1	3	24
29	3	Pb2	2	24
30	3	Pb3	2	36
31	3	TW2	3	48
32	3	Pb4	2	48
33	3	Pb5	2	60
34	3	Pb6	2	72
35	3	Pb7	2	84
36	3	Pb8	2	96
37	4	Pa0	1	0
38	4	TW0	3	0
39	4	Pb0	2	0
40	4	Pa1	1	8
41	4	Pb1	2	12
42	4	Pa2	1	16
43	4	Pa3	1	24
44	4	TW1	3	24
45	4	Pb2	2	24
46	4	Pa4	1	32
47	4	Pb3	2	36
48	4	Pa5	1	40
49	4	Pa6	1	48
50	4	TW2	3	48
51	4	Pb4	2	48
52	4	Pa7	1	56
53	4	Pb5	2	60
54	4	Pa8	1	64
55	4	Pa9	1	72
56	4	TW3	3	72
57	4	Pb6	2	72
58	4	Pa10	1	80
59	4	Pb7	2	84
60	4	Pa11	1	88
61	4	TW4	3	96
62	4	Pb8	2	96
63	4	Pb9	2	108
64	4	TW5	3	120
65	4	Pb10	2	120
66	4	Pb11	2	132
67	4	Pb12	2	144
68	4	Pb13	2	156
69	4	Pb14	2	168
70	4	Pb15	2	180
71	4	Pb16	2	192
72	4	Pb17	2	204
73	5	Pb0	2	0
74	5	Pa0	1	0
75	5	Pa1	1	8
76	5	Pb1	2	12
77	5	Pa2	1	16
78	5	Pb2	2	24
79	5	Pa3	1	24
80	5	Pa4	1	32
81	5	Pb3	2	36
82	5	Pa5	1	40
83	5	Pb4	2	48
84	5	Pa6	1	48
85	5	Pa7	1	56
86	5	Pb5	2	60
87	5	Pa8	1	64
88	5	Pb6	2	72
89	5	Pa9	1	72
90	5	Pa10	1	80
91	5	Pb7	2	84
92	5	Pa11	1	88
93	5	Pb8	2	96
94	5	Pb9	2	108
95	5	Pb10	2	120
96	5	Pb11	2	132
97	5	Pb12	2	144
98	5	Pb13	2	156
99	5	Pb14	2	168
100	5	Pb15	2	180
101	5	Pb16	2	192
102	5	Pb17	2	204
103	5	Pb18	2	216
104	5	Pb19	2	228
105	5	Pb20	2	240
106	5	Pb21	2	252
107	5	Pb22	2	264
108	5	Pb23	2	276
109	6	Pb0	2	0
110	6	Pa0	1	0
111	6	Pa1	1	8
112	6	Pb1	2	12
113	6	Pa2	1	16
114	6	Pb2	2	24
115	6	Pa3	1	24
116	6	Pa4	1	32
117	6	Pb3	2	36
118	6	Pa5	1	40
119	6	Pb4	2	48
120	6	Pa6	1	48
121	6	Pa7	1	56
122	6	Pb5	2	60
123	6	Pa8	1	64
124	6	Pa9	1	72
125	6	Pa10	1	80
126	6	Pa11	1	88
127	7	Pa0	1	0
128	7	Pa1	1	8
129	7	Pa2	1	16
130	7	Pa3	1	24
131	7	Pa4	1	32
132	7	Pa5	1	40
133	7	Pa6	1	48
134	7	Pa7	1	56
135	7	Pa8	1	64
136	7	Pa9	1	72
137	7	Pa10	1	80
138	7	Pa11	1	88
139	7	Pa12	1	96
140	7	Pa13	1	104
141	7	Pa14	1	112
142	7	Pa15	1	120
143	7	Pa16	1	128
144	7	Pa17	1	136
145	8	TW0	3	0
146	8	Pb0	2	0
147	8	Pa0	1	0
148	8	Pa1	1	8
149	8	Pb1	2	12
150	8	Pb2	2	24
151	9	Pa0	1	0
152	9	TW0	3	0
153	9	Pa1	1	8
154	9	Pa2	1	16
155	9	Pa3	1	24
156	9	TW1	3	24
157	9	Pa4	1	32
158	9	Pa5	1	40
159	9	Pa6	1	48
160	9	TW2	3	48
161	9	Pa7	1	56
162	9	Pa8	1	64
163	9	Pa9	1	72
164	9	TW3	3	72
165	9	Pa10	1	80
166	9	Pa11	1	88
167	9	Pa12	1	96
168	9	TW4	3	96
169	9	Pa13	1	104
170	9	Pa14	1	112
171	9	Pa15	1	120
172	9	TW5	3	120
173	9	Pa16	1	128
174	9	Pa17	1	136
175	9	Pa18	1	144
176	9	TW6	3	144
177	9	Pa19	1	152
178	9	Pa20	1	160
179	9	Pa21	1	168
180	9	TW7	3	168
181	9	Pa22	1	176
182	9	Pa23	1	184
183	9	Pa24	1	192
184	9	TW8	3	192
185	9	Pa25	1	200
186	9	Pa26	1	208
187	10	Pb0	2	0
188	10	TW0	3	0
189	10	Pa0	1	0
190	10	Pa1	1	8
191	10	Pb1	2	12
192	10	Pa2	1	16
193	11	Pa0	1	0
194	11	Pb0	2	0
195	11	Pa1	1	8
196	11	Pb1	2	12
197	11	Pa2	1	16
198	11	Pb2	2	24
199	12	Pa0	1	0
200	12	Pa1	1	8
201	12	Pa2	1	16
202	12	Pa3	1	24
203	12	Pa4	1	32
204	12	Pa5	1	40
205	12	Pa6	1	48
206	12	Pa7	1	56
207	12	Pa8	1	64
208	12	Pa9	1	72
209	12	Pa10	1	80
210	12	Pa11	1	88
211	12	Pa12	1	96
212	12	Pa13	1	104
213	12	Pa14	1	112
214	12	Pa15	1	120
215	12	Pa16	1	128
216	12	Pa17	1	136
217	12	Pa18	1	144
218	12	Pa19	1	152
219	12	Pa20	1	160
220	12	Pa21	1	168
221	12	Pa22	1	176
222	12	Pa23	1	184
223	12	Pa24	1	192
224	12	Pa25	1	200
225	12	Pa26	1	208
226	12	Pa27	1	216
227	12	Pa28	1	224
228	12	Pa29	1	232
229	12	Pa30	1	240
230	12	Pa31	1	248
231	12	Pa32	1	256
232	12	Pa33	1	264
233	12	Pa34	1	272
234	12	Pa35	1	280
235	13	Pa0	1	0
236	13	Pa1	1	8
237	13	Pa2	1	16
238	13	Pa3	1	24
239	13	Pa4	1	32
240	13	Pa5	1	40
241	14	Pb0	2	0
242	14	Pa0	1	0
243	14	Pa1	1	8
244	14	Pb1	2	12
245	14	Pa2	1	16
246	14	Pb2	2	24
247	14	Pa3	1	24
248	14	Pa4	1	32
249	14	Pb3	2	36
250	14	Pa5	1	40
251	14	Pb4	2	48
252	14	Pb5	2	60
253	14	Pb6	2	72
254	14	Pb7	2	84
255	14	Pb8	2	96
256	14	Pb9	2	108
257	14	Pb10	2	120
258	14	Pb11	2	132
259	15	Pa0	1	0
260	15	Pb0	2	0
261	15	Pa1	1	8
262	15	Pb1	2	12
263	15	Pa2	1	16
264	15	Pa3	1	24
265	15	Pb2	2	24
266	15	Pa4	1	32
267	15	Pb3	2	36
268	15	Pa5	1	40
269	15	Pb4	2	48
270	15	Pb5	2	60
271	16	TW0	3	0
272	16	Pa0	1	0
273	16	Pb0	2	0
274	16	Pa1	1	8
275	16	Pb1	2	12
276	16	Pa2	1	16
277	16	TW1	3	24
278	16	Pa3	1	24
279	16	Pb2	2	24
280	16	Pa4	1	32
281	16	Pb3	2	36
282	16	Pa5	1	40
283	16	TW2	3	48
284	16	Pb4	2	48
285	16	Pb5	2	60
286	16	Pb6	2	72
287	16	Pb7	2	84
288	16	Pb8	2	96
289	17	Pa0	1	0
290	17	TW0	3	0
291	17	Pa1	1	8
292	17	Pa2	1	16
293	17	Pa3	1	24
294	17	TW1	3	24
295	17	Pa4	1	32
296	17	Pa5	1	40
297	17	Pa6	1	48
298	17	TW2	3	48
299	17	Pa7	1	56
300	17	Pa8	1	64
301	18	Pa0	1	0
302	18	Pb0	2	0
303	18	Pa1	1	8
304	18	Pb1	2	12
305	18	Pa2	1	16
306	18	Pa3	1	24
307	18	Pb2	2	24
308	18	Pa4	1	32
309	18	Pb3	2	36
310	18	Pa5	1	40
311	18	Pa6	1	48
312	18	Pb4	2	48
313	18	Pa7	1	56
314	18	Pb5	2	60
315	18	Pa8	1	64
316	18	Pb6	2	72
317	18	Pb7	2	84
318	18	Pb8	2	96
\.


--
-- Name: fab_fab_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.fab_fab_id_seq', 1, true);


--
-- Name: machine_observation_observation_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.machine_observation_observation_id_seq', 33072, true);


--
-- Name: machine_type_machine_type_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.machine_type_machine_type_id_seq', 3, true);


--
-- Name: process_event_event_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.process_event_event_id_seq', 3816, true);


--
-- Name: product_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.product_product_id_seq', 3, true);


--
-- Name: route_route_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.route_route_id_seq', 3, true);


--
-- Name: simulation_run_run_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.simulation_run_run_id_seq', 24, true);


--
-- Name: state_interval_state_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.state_interval_state_id_seq', 10713, true);


--
-- Name: transducer_reading_reading_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.transducer_reading_reading_id_seq', 6282, true);


--
-- Name: transducer_transducer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.transducer_transducer_id_seq', 7, true);


--
-- Name: wafer_lot_lot_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.wafer_lot_lot_id_seq', 318, true);


--
-- Name: fab fab_fab_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fab
    ADD CONSTRAINT fab_fab_name_key UNIQUE (fab_name);


--
-- Name: fab fab_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fab
    ADD CONSTRAINT fab_pkey PRIMARY KEY (fab_id);


--
-- Name: machine_observation machine_observation_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.machine_observation
    ADD CONSTRAINT machine_observation_pkey PRIMARY KEY (observation_id);


--
-- Name: machine machine_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.machine
    ADD CONSTRAINT machine_pkey PRIMARY KEY (machine_id);


--
-- Name: machine_type machine_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.machine_type
    ADD CONSTRAINT machine_type_pkey PRIMARY KEY (machine_type_id);


--
-- Name: machine_type machine_type_type_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.machine_type
    ADD CONSTRAINT machine_type_type_name_key UNIQUE (type_name);


--
-- Name: process_event process_event_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.process_event
    ADD CONSTRAINT process_event_pkey PRIMARY KEY (event_id);


--
-- Name: process_step process_step_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.process_step
    ADD CONSTRAINT process_step_pkey PRIMARY KEY (route_id, step_id);


--
-- Name: product product_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (product_id);


--
-- Name: product product_product_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_product_name_key UNIQUE (product_name);


--
-- Name: route route_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.route
    ADD CONSTRAINT route_pkey PRIMARY KEY (route_id);


--
-- Name: simulation_run simulation_run_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.simulation_run
    ADD CONSTRAINT simulation_run_pkey PRIMARY KEY (run_id);


--
-- Name: simulation_run simulation_run_run_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.simulation_run
    ADD CONSTRAINT simulation_run_run_name_key UNIQUE (run_name);


--
-- Name: state_interval state_interval_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.state_interval
    ADD CONSTRAINT state_interval_pkey PRIMARY KEY (state_id);


--
-- Name: state_type state_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.state_type
    ADD CONSTRAINT state_type_pkey PRIMARY KEY (state_code);


--
-- Name: transducer transducer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transducer
    ADD CONSTRAINT transducer_pkey PRIMARY KEY (transducer_id);


--
-- Name: transducer_reading transducer_reading_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transducer_reading
    ADD CONSTRAINT transducer_reading_pkey PRIMARY KEY (reading_id);


--
-- Name: transducer transducer_transducer_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transducer
    ADD CONSTRAINT transducer_transducer_name_key UNIQUE (transducer_name);


--
-- Name: wafer_lot wafer_lot_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wafer_lot
    ADD CONSTRAINT wafer_lot_pkey PRIMARY KEY (lot_id);


--
-- Name: idx_machine_observation_machine; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_machine_observation_machine ON public.machine_observation USING btree (machine_id);


--
-- Name: idx_machine_observation_run; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_machine_observation_run ON public.machine_observation USING btree (run_id);


--
-- Name: idx_machine_observation_run_machine; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_machine_observation_run_machine ON public.machine_observation USING btree (run_id, machine_id);


--
-- Name: idx_machine_observation_run_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_machine_observation_run_time ON public.machine_observation USING btree (run_id, simulation_time);


--
-- Name: idx_machine_observation_state; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_machine_observation_state ON public.machine_observation USING btree (machine_ready);


--
-- Name: idx_machine_observation_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_machine_observation_time ON public.machine_observation USING btree (simulation_time);


--
-- Name: idx_machine_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_machine_type ON public.machine USING btree (machine_type);


--
-- Name: idx_process_event_run_machine; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_process_event_run_machine ON public.process_event USING btree (run_id, machine_id);


--
-- Name: idx_simulation_run_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_simulation_run_name ON public.simulation_run USING btree (run_name);


--
-- Name: idx_simulation_run_timestamp; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_simulation_run_timestamp ON public.simulation_run USING btree (run_timestamp DESC);


--
-- Name: idx_state_interval_run_machine; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_state_interval_run_machine ON public.state_interval USING btree (run_id, machine_id);


--
-- Name: idx_transducer_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_transducer_name ON public.transducer USING btree (transducer_name);


--
-- Name: idx_transducer_reading_run; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_transducer_reading_run ON public.transducer_reading USING btree (run_id);


--
-- Name: idx_transducer_reading_run_transducer; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_transducer_reading_run_transducer ON public.transducer_reading USING btree (run_id, transducer_id);


--
-- Name: idx_transducer_reading_time; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_transducer_reading_time ON public.transducer_reading USING btree (simulation_time);


--
-- Name: idx_transducer_reading_transducer; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_transducer_reading_transducer ON public.transducer_reading USING btree (transducer_id);


--
-- Name: idx_wafer_lot_run; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_wafer_lot_run ON public.wafer_lot USING btree (run_id);


--
-- Name: machine_observation machine_observation_machine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.machine_observation
    ADD CONSTRAINT machine_observation_machine_id_fkey FOREIGN KEY (machine_id) REFERENCES public.machine(machine_id) ON DELETE CASCADE;


--
-- Name: machine_observation machine_observation_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.machine_observation
    ADD CONSTRAINT machine_observation_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.simulation_run(run_id) ON DELETE CASCADE;


--
-- Name: process_event process_event_lot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.process_event
    ADD CONSTRAINT process_event_lot_id_fkey FOREIGN KEY (lot_id) REFERENCES public.wafer_lot(lot_id) ON DELETE CASCADE;


--
-- Name: process_event process_event_machine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.process_event
    ADD CONSTRAINT process_event_machine_id_fkey FOREIGN KEY (machine_id) REFERENCES public.machine(machine_id) ON DELETE CASCADE;


--
-- Name: process_event process_event_route_id_step_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.process_event
    ADD CONSTRAINT process_event_route_id_step_id_fkey FOREIGN KEY (route_id, step_id) REFERENCES public.process_step(route_id, step_id);


--
-- Name: process_event process_event_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.process_event
    ADD CONSTRAINT process_event_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.simulation_run(run_id) ON DELETE CASCADE;


--
-- Name: process_step process_step_machine_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.process_step
    ADD CONSTRAINT process_step_machine_type_id_fkey FOREIGN KEY (machine_type_id) REFERENCES public.machine_type(machine_type_id);


--
-- Name: process_step process_step_route_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.process_step
    ADD CONSTRAINT process_step_route_id_fkey FOREIGN KEY (route_id) REFERENCES public.route(route_id) ON DELETE CASCADE;


--
-- Name: route route_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.route
    ADD CONSTRAINT route_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.product(product_id) ON DELETE CASCADE;


--
-- Name: state_interval state_interval_machine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.state_interval
    ADD CONSTRAINT state_interval_machine_id_fkey FOREIGN KEY (machine_id) REFERENCES public.machine(machine_id) ON DELETE CASCADE;


--
-- Name: state_interval state_interval_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.state_interval
    ADD CONSTRAINT state_interval_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.simulation_run(run_id) ON DELETE CASCADE;


--
-- Name: state_interval state_interval_state_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.state_interval
    ADD CONSTRAINT state_interval_state_code_fkey FOREIGN KEY (state_code) REFERENCES public.state_type(state_code);


--
-- Name: transducer_reading transducer_reading_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transducer_reading
    ADD CONSTRAINT transducer_reading_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.simulation_run(run_id) ON DELETE CASCADE;


--
-- Name: transducer_reading transducer_reading_transducer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transducer_reading
    ADD CONSTRAINT transducer_reading_transducer_id_fkey FOREIGN KEY (transducer_id) REFERENCES public.transducer(transducer_id) ON DELETE CASCADE;


--
-- Name: wafer_lot wafer_lot_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wafer_lot
    ADD CONSTRAINT wafer_lot_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.product(product_id);


--
-- Name: wafer_lot wafer_lot_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.wafer_lot
    ADD CONSTRAINT wafer_lot_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.simulation_run(run_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict S0XFLdc9nATEDIZAI7qFfOE2trQtd0qLu99ATP6lSIGaOTJZvPsvBa6XoblUU0x

