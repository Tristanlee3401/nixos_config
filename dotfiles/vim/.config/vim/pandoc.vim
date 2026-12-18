" Compile markdown/text to PDF with pandoc and open it in zathura
function! s:PandocBuild() abort
	let l:pdf = expand('%:p:r') . '.pdf'
	let l:out = system(['pandoc', '-f', 'markdown-smart', expand('%:p'),
				\ '-o', l:pdf, '--pdf-engine=xelatex'])
	if v:shell_error
		echo l:out
		return
	endif
	if !exists('b:zathura') || job_status(b:zathura) !=# 'run'
		let b:zathura = job_start(['zathura', l:pdf])
	endif
endfunction

function! s:PandocOn() abort
	let b:pandoc_auto = 1
	write
endfunction

augroup pandoc
	autocmd!
	autocmd FileType markdown,text nnoremap <buffer> <localleader>ll :call <SID>PandocOn()<CR>
	autocmd FileType markdown,text nnoremap <buffer> <localleader>lk :let b:pandoc_auto = 0<CR>
	autocmd BufWritePost *.md,*.txt if get(b:, 'pandoc_auto', 0) | call s:PandocBuild() | endif
augroup END
