<?php

namespace App\Models;

use App\Models\Concerns\IsDocumentLine;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable(['position', 'description', 'quantity', 'unit', 'unit_price', 'vat_rate'])]
class QuoteLine extends Model
{
    use IsDocumentLine;

    public $timestamps = false;

    /** @return BelongsTo<Quote, $this> */
    public function quote(): BelongsTo
    {
        return $this->belongsTo(Quote::class);
    }
}
