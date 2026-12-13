<?php

namespace App\Models\Concerns;

use App\Models\InvoiceLine;
use App\Models\QuoteLine;
use Illuminate\Database\Eloquent\Collection;
use RoundingMode;

/**
 * Totals of a quote or invoice: net per line, VAT per rate.
 *
 * @property-read Collection<int, InvoiceLine|QuoteLine> $lines
 */
trait HasDocumentTotals
{
    /**
     * The net total, VAT per rate and the total to pay, as decimal strings.
     *
     * @return array{net: numeric-string, vat: numeric-string, gross: numeric-string, vat_rates: list<array{rate: numeric-string, net: numeric-string, vat: numeric-string}>}
     */
    public function totals(): array
    {
        /** @var array<string, array{rate: numeric-string, net: numeric-string}> $byRate */
        $byRate = [];
        foreach ($this->lines as $line) {
            $sum = $byRate[$line->vat_rate]['net'] ?? '0';
            $byRate[$line->vat_rate] = ['rate' => $line->vat_rate, 'net' => bcadd($sum, $line->net(), 2)];
        }
        usort($byRate, fn (array $a, array $b) => bccomp($b['rate'], $a['rate'], 2));

        $rates = [];
        $net = $vat = '0';
        foreach ($byRate as ['rate' => $rate, 'net' => $rateNet]) {
            $rateVat = bcround(bcdiv(bcmul($rateNet, $rate, 4), '100', 6), 2, RoundingMode::HalfAwayFromZero);
            $rates[] = ['rate' => $rate, 'net' => $rateNet, 'vat' => $rateVat];
            $net = bcadd($net, $rateNet, 2);
            $vat = bcadd($vat, $rateVat, 2);
        }

        return ['net' => $net, 'vat' => $vat, 'gross' => bcadd($net, $vat, 2), 'vat_rates' => $rates];
    }

    /**
     * The next number of [year] for the company, such as 2026-0001. Call it inside a transaction
     * holding the company's row lock, so two documents never get the same number.
     */
    protected function nextNumber(int $year): string
    {
        $next = 1 + (int) self::query()
            ->where('company_id', $this->company_id)
            ->where('number', 'like', $year.'-%')
            ->pluck('number')
            ->map(fn (mixed $number) => is_string($number) ? (int) substr($number, 5) : 0)
            ->max();

        return sprintf('%d-%04d', $year, $next);
    }
}
