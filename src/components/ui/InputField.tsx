export interface InputFormProps {
label: string
placeholder: string
value?: string
type?: string
large?: boolean
onChange?: (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => void
}

/**

@component Campo de Formulário Genérico
@description Componente reutilizável para inputs e textareas em formulários
@security NOTA: Componente seguro por design, sem vulnerabilidades conhecidas
@security CONSIDERAÇÕES DE SEGURANÇA PARA CAMPOS DE FORMULÁRIO
@security SANITIZAÇÃO DE ENTRADA
Embora este componente não faça sanitização, ele deve ser usado em conjunto
com validação no nível do contrato inteligente para prevenir entradas maliciosas.
@security TIPOS DE CAMPO
O parâmetro type permite definir o tipo de input (ex: "number", "text"),
ajudando a prevenir entradas inválidas já na interface.
@security TAMANHO DO CAMPO
O parâmetro large determina se é um input simples ou textarea,
adequando a interface ao tipo de dado esperado.
@critical IMPORTANTE: Para campos que interagem com contratos inteligentes,
a validação adicional deve ser implementada nos componentes que usam
este InputForm, especialmente para valores numéricos (ex: preços)
*/
export function InputForm({ label, placeholder, value, type, large, onChange }: InputFormProps) {
return (
<div className="flex flex-col gap-1.5">
<label className="text-zinc-600 font-medium text-sm">{label}</label>
{large ? (
<textarea
className={bg-white py-2 px-3 border border-zinc-300 placeholder:text-zinc-500 text-zinc-900 shadow-xs rounded-lg focus:ring-[4px] focus:ring-zinc-400/15 focus:outline-none h-24 align-text-top}
placeholder={placeholder}
value={value || ""}
onChange={onChange}
/>
) : (
<input
className={bg-white py-2 px-3 border border-zinc-300 placeholder:text-zinc-500 text-zinc-900 shadow-xs rounded-lg focus:ring-[4px] focus:ring-zinc-400/15 focus:outline-none}
type={type}
placeholder={placeholder}
value={value || ""}
onChange={onChange}
/>
)}
</div>
)
}