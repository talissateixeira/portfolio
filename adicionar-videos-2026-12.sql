-- Adiciona 5 vídeos ao portfólio (D'Bianco, Rejuv x2, Mente nas Vendas, NFelo).
-- COMO USAR: Supabase (projeto "Talissa ADM") > SQL Editor > New query > cole tudo > Run.
-- Se rodar duas vezes, não duplica.
insert into videos (titulo, marca, nicho, link, capa_url, preview_url, ordem, visivel)
select n.titulo, n.marca, n.nicho, n.link, n.capa_url, n.preview_url,
       (select coalesce(max(ordem), 0) from videos) + n.pos, true
from (values
  (1, 'D''Bianco', 'D''Bianco', 'Hair Care', 'https://youtu.be/1I9fqTjXjek', 'capas-portfolio/dbianco.jpg', 'videos-portfolio/dbianco.mp4'),
  (2, 'Rejuv Kit', 'Rejuv', 'Skincare', 'https://youtu.be/e85ahe6MhlI', 'capas-portfolio/rejuv-kit.jpg', 'videos-portfolio/rejuv-kit.mp4'),
  (3, 'Rejuv Dense', 'Rejuv', 'Skincare', 'https://youtu.be/hYb2mpMyn0U', 'capas-portfolio/rejuv-dense.jpg', 'videos-portfolio/rejuv-dense.mp4'),
  (4, 'Mente nas Vendas', 'Mente nas Vendas', 'Educação e Negócios', 'https://youtu.be/K8sfRg0vsy8', 'capas-portfolio/mente-nas-vendas.jpg', 'videos-portfolio/mente-nas-vendas.mp4'),
  (5, 'NFelo', 'NFelo', 'Educação e Negócios', 'https://youtu.be/ZBt6twprswU', 'capas-portfolio/nfelo.jpg', 'videos-portfolio/nfelo.mp4')
) as n(pos, titulo, marca, nicho, link, capa_url, preview_url)
where not exists (select 1 from videos v where v.link = n.link);
