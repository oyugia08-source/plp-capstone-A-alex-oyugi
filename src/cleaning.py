
import pandas as pd


def clean_olist_data(datasets):

    cleaned_datasets = {}
    log = []

    date_columns = {
        'Orders': [
            'order_purchase_timestamp',
            'order_approved_at',
            'order_delivered_carrier_date',
            'order_delivered_customer_date',
            'order_estimated_delivery_date'
        ],
        'Order Items': ['shipping_limit_date'],
        'Reviews': [
            'review_creation_date',
            'review_answer_timestamp'
        ]
    }

    for name, original_df in datasets.items():

        df = original_df.copy()
        initial_rows = len(df)

        # Remove exact duplicate rows
        duplicates = df.duplicated().sum()
        df = df.drop_duplicates()

        log.append({
            'Dataset': name,
            'Action': 'Remove exact duplicate rows',
            'Records Affected': int(duplicates),
            'Details': 'Exact duplicate rows removed'
        })

        # Trim whitespace from text columns
        for column in df.select_dtypes(include=['object']).columns:

            before = df[column].copy()

            df[column] = df[column].apply(
                lambda x: x.strip() if isinstance(x, str) else x
            )

            changed = int(
                (before.fillna('').astype(str) !=
                 df[column].fillna('').astype(str)).sum()
            )

            if changed > 0:
                log.append({
                    'Dataset': name,
                    'Action': 'Trim text whitespace',
                    'Records Affected': changed,
                    'Details': f'Whitespace removed from {column}'
                })

        # Convert date columns
        for column in date_columns.get(name, []):

            if column in df.columns:

                missing_before = df[column].isna().sum()

                df[column] = pd.to_datetime(
                    df[column],
                    errors='coerce'
                )

                invalid_dates = int(
                    df[column].isna().sum() - missing_before
                )

                log.append({
                    'Dataset': name,
                    'Action': 'Convert date column',
                    'Records Affected': invalid_dates,
                    'Details': f'{column} converted to datetime'
                })

        cleaned_datasets[name] = df

        log.append({
            'Dataset': name,
            'Action': 'Final row count',
            'Records Affected': len(df),
            'Details': f'Original: {initial_rows}; Cleaned: {len(df)}'
        })

    cleaning_log = pd.DataFrame(log)

    return cleaned_datasets, cleaning_log
