-- Enable only the typed Manga authority operations after both endpoint handlers are installed.
update loxada_link.peer_key set capabilities=array['ping','manga.authority.grant','manga.authority.no_grant'] where peer='manga-v3-classroom' and direction='send' and enabled;
update loxada_link.peer_key set capabilities=array['ping','manga.authority.intent','manga.authority.terminal'] where peer='manga-v3-classroom' and direction='receive' and enabled;
notify pgrst,'reload schema';
