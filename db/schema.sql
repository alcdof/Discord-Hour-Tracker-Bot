-- public.guilds definition

-- Drop table

-- DROP TABLE public.guilds;

CREATE TABLE public.guilds (
	id int8 NOT NULL,
	announcements_channel int8 NULL,
	admin_role int8 NULL,
	CONSTRAINT guilds_pkey PRIMARY KEY (id)
);


-- public.moderation_logs definition

-- Drop table

-- DROP TABLE public.moderation_logs;

CREATE TABLE public.moderation_logs (
	id serial4 NOT NULL,
	guild_id int8 NOT NULL,
	moderator_id int8 NOT NULL,
	"action" text NOT NULL,
	details text NULL,
	created_at timestamp DEFAULT CURRENT_TIMESTAMP NULL,
	CONSTRAINT moderation_logs_pkey PRIMARY KEY (id)
);


-- public.users definition

-- Drop table

-- DROP TABLE public.users;

CREATE TABLE public.users (
	id int8 NOT NULL,
	fuso text DEFAULT 'America/Sao_Paulo'::text NULL,
	created_at timestamp DEFAULT CURRENT_TIMESTAMP NULL,
	CONSTRAINT users_pkey PRIMARY KEY (id)
);


-- public.goals definition

-- Drop table

-- DROP TABLE public.goals;

CREATE TABLE public.goals (
	user_id int8 NOT NULL,
	minutes_per_day int4 NOT NULL,
	CONSTRAINT goals_pkey PRIMARY KEY (user_id),
	CONSTRAINT goals_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);


-- public.subjects definition

-- Drop table

-- DROP TABLE public.subjects;

CREATE TABLE public.subjects (
	id serial4 NOT NULL,
	user_id int8 NOT NULL,
	"name" text NOT NULL,
	CONSTRAINT subjects_pkey PRIMARY KEY (id),
	CONSTRAINT subjects_user_id_name_key UNIQUE (user_id, name),
	CONSTRAINT subjects_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);


-- public.sessions definition

-- Drop table

-- DROP TABLE public.sessions;

CREATE TABLE public.sessions (
	id serial4 NOT NULL,
	user_id int8 NOT NULL,
	subject_id int4 NOT NULL,
	minutes int4 NOT NULL,
	note text NULL,
	created_at timestamp DEFAULT CURRENT_TIMESTAMP NULL,
	CONSTRAINT sessions_minutes_check CHECK ((minutes > 0)),
	CONSTRAINT sessions_pkey PRIMARY KEY (id),
	CONSTRAINT sessions_subject_id_fkey FOREIGN KEY (subject_id) REFERENCES public.subjects(id),
	CONSTRAINT sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);