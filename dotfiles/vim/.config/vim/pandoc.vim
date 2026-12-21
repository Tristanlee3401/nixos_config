" Compile markdown/text to PDF with pandoc and open it in zathura
function! s:pandoc_build() abort
	let l:pdf = expand('%:p:r') . '.pdf'
	let l:out = system(['pandoc', '-f', 'markdown-smart', expand('%:p'),
				\ '-o', l:pdf, '--pdf-engine=xelatex'])
	if v:shell_error
		echo l:out
		return
	endif
	if exists('b:zathura') && job_status(b:zathura) ==# 'run'
		return
	endif
	let b:zathura = job_start(['zathura', l:pdf])
endfunction

function! s:pandoc_on() abort
	let b:pandoc_auto = 1
	write
endfunction

augroup pandoc
	autocmd!
	autocmd FileType markdown,text nnoremap <buffer> <localleader>ll
				\ :call <SID>pandoc_on()<CR>
	autocmd FileType markdown,text nnoremap <buffer> <localleader>lk
				\ :let b:pandoc_auto = 0<CR>
	autocmd BufWritePost *.md,*.txt
				\ if get(b:, 'pandoc_auto', 0) | call s:pandoc_build() | endif
augroup END
