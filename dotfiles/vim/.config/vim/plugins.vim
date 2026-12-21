let s:plugin_dir = expand('~/.local/share/vim/plugged')
let s:github = 'https://github.com/'

call mkdir(s:plugin_dir, 'p')

" Plugins are cloned on first start, then left as they are.
function! s:clone(repo, path) abort
	if isdirectory(a:path)
		return
	endif
	execute '!git clone --depth=1 ' . shellescape(s:github . a:repo)
				\ . ' ' . shellescape(a:path)
endfunction

function! s:ensure(repo) abort
	let l:path = s:plugin_dir . '/' . split(a:repo, '/')[-1]

	call s:clone(a:repo, l:path)
	execute 'set runtimepath^=' . fnameescape(l:path)
endfunction

call s:ensure('ghifarit53/tokyonight-vim')
call s:ensure('junegunn/fzf')
call s:ensure('junegunn/fzf.vim')
call s:ensure('lervag/vimtex')
call s:ensure('raimondi/delimitMate')
