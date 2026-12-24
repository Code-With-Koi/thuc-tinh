update public.quests
set title = 'Trả lời quiz: Nhu cầu nước của cơ thể'
where id = 'q7';

notify pgrst, 'reload schema';