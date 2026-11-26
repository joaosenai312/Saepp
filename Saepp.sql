CREATE TABLE colaboradores (
    id SERIAL PRIMARY KEY,
    nome varchar(120) not null,
    email varchar(120) not null unique,
    senha varchar(100) not null,
    ativo BOOLEAN DEFAULT TRUE
);

CREATE TABLE categorias (
    id SERIAL PRIMARY KEY,
    nome varchar(100) not null unique
);

CREATE TABLE tarefas (
    id SERIAL PRIMARY KEY,
    titulo varchar(100) not null,
    prazo_entrega date not null,
    data_criacao timestamp default now(),
    status varchar(20) default 'Pendente' check (status in ('Pendente', 'Em andamento', 'Concluída')),
    id_colaborador int not null references colaboradores(id),
    id_categoria int not null references categorias(id)
);

CREATE TABLE historico_tarefas (
    id SERIAL PRIMARY KEY,
    id_tarefa int,
    mensagem varchar(200) not null,
    data_registro timestamp default now()
);

create view vw_painel_principal as
select c.nome as colaborador, t.titulo, cat.nome as categoria, t.prazo_entrega, t.status
from tarefas t
join colaboradores c on t.id_colaborador = c.id
join categorias cat on t.id_categoria = cat.id;

create view vw_cronograma_prazos as
select t.status, (t.prazo_entrega - current_date) as dias_restantes, t.prazo_entrega, c.nome, t.titulo
from tarefas t
join colaboradores c on t.id_colaborador = c.id
order by t.prazo_entrega;


create function fn_buscar_colaboradores(termo text)
returns setof colaboradores as $$
begin
    return query
    select * from colaboradores
    where nome ilike '%' || termo || '%' or email ilike '%' || termo || '%';
end;
$$ language plpgsql;


create function validar_tarefa() 
returns trigger as $$
begin
    if not exists (select 1 from colaboradores where id = new.id_colaborador and ativo = true) then
        raise exception 'Colaborador inativo ou nao encontrado';
    end if;

    new.data_criacao := now();

    insert into historico_tarefas (id_tarefa, mensagem)
    values (new.id, 'Tarefa criada: ' || new.titulo);

    return new;
end;
$$ language plpgsql;

create trigger trg_validar_tarefa
before insert on tarefas
for each row
execute function validar_tarefa();

INSERT INTO colaboradores (nome, email, senha, ativo) VALUES
('Gabriel Lima', 'limao@email.com', 'limaozinho', false),
('Arthur Melzi', '6767@email.com', 'meldeabelha', true),
('Arthur Hipólito', 'gamer123@email.com', 'hipolitozao', true);

INSERT INTO categorias (nome) VALUES
('Desenvolvimento de sistemas'),
('Banco de dados'),
('Inovação');

INSERT INTO tarefas (titulo, prazo_entrega, status, id_colaborador, id_categoria) VALUES
('Criar um site', '2026-12-06', 'Em andamento', 3, 1),
('Fazer uma base do conceito', '2026-12-07', 'Pendente', 2, 2),
('Mostrar projeto para o cliente', '2026-12-03', 'Pendente', 3, 3);

